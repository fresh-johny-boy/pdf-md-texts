#!/usr/bin/env node
import { readFile, writeFile, mkdtemp, rm, cp, rename, stat } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join, basename, extname, resolve, dirname } from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import yaml from 'js-yaml';
import { sanitize } from '../lib/sanitize.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(HERE, '..');

function usage() {
  console.log(`make-pdf — turn AI-generated Markdown into a branded enterprise PDF.

Usage:
  make-pdf <input.md> [-o output.pdf] [--keep-staging]

Options:
  -o, --output <path>   Destination PDF path (default: <input>.pdf next to the input).
  --keep-staging        Preserve the temp staging directory for debugging.
  -h, --help            Show this help.
`);
}

function parseArgs(argv) {
  const args = { input: null, output: null, keepStaging: false };
  const rest = [];
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '-h' || a === '--help') {
      usage();
      process.exit(0);
    } else if (a === '-o' || a === '--output') {
      args.output = argv[++i];
    } else if (a === '--keep-staging') {
      args.keepStaging = true;
    } else if (a.startsWith('-')) {
      console.error(`Unknown option: ${a}`);
      usage();
      process.exit(2);
    } else {
      rest.push(a);
    }
  }
  if (rest.length !== 1) {
    usage();
    process.exit(2);
  }
  args.input = rest[0];
  return args;
}

function run(cmd, cmdArgs, opts = {}) {
  return new Promise((resolve, reject) => {
    const child = spawn(cmd, cmdArgs, { stdio: 'inherit', ...opts });
    child.on('error', reject);
    child.on('exit', (code) => {
      if (code === 0) resolve();
      else reject(new Error(`${cmd} exited with code ${code}`));
    });
  });
}

async function pathExists(p) {
  try {
    await stat(p);
    return true;
  } catch {
    return false;
  }
}

async function main() {
  const { input, output, keepStaging } = parseArgs(process.argv.slice(2));

  const inputPath = resolve(input);
  if (!(await pathExists(inputPath))) {
    console.error(`Input not found: ${inputPath}`);
    process.exit(1);
  }

  const base = basename(inputPath, extname(inputPath));
  const outputPath = resolve(output ?? join(dirname(inputPath), `${base}.pdf`));

  const staging = await mkdtemp(join(tmpdir(), 'make-pdf-'));
  try {
    const raw = await readFile(inputPath, 'utf8');
    const clean = await sanitize(raw);

    const stagedMd = join(staging, `${base}.md`);
    await writeFile(stagedMd, clean, 'utf8');

    // Copy brand + extension config so Quarto auto-detects them.
    await cp(join(ROOT, '_brand.yml'), join(staging, '_brand.yml'));
    await cp(join(ROOT, '_extensions'), join(staging, '_extensions'), { recursive: true });

    // Pull the operator's brand signature from _brand.yml and forward it to
    // Pandoc as metadata so the template can stamp it on every page.
    const brandArgs = [];
    try {
      const brandRaw = await readFile(join(ROOT, '_brand.yml'), 'utf8');
      const brand = yaml.load(brandRaw) ?? {};
      const name = brand?.meta?.['prepared-by']?.name;
      const email = brand?.meta?.['prepared-by']?.email;
      if (name) brandArgs.push('--metadata', `brand-name=${name}`);
      if (email) brandArgs.push('--metadata', `brand-email=${email}`);
    } catch {
      // No brand metadata is fine; template falls back to frontmatter author/contact.
    }

    const stagedPdf = join(staging, `${base}.pdf`);
    await run(
      'quarto',
      ['render', stagedMd, '--to', 'enterprise-typst', '--output', `${base}.pdf`, ...brandArgs],
      { cwd: staging },
    );

    if (!(await pathExists(stagedPdf))) {
      throw new Error(`Quarto completed but no PDF at ${stagedPdf}`);
    }

    await rename(stagedPdf, outputPath).catch(async (err) => {
      // rename fails across devices; fall back to copy.
      if (err.code === 'EXDEV') {
        await cp(stagedPdf, outputPath);
      } else {
        throw err;
      }
    });

    console.log(`Wrote ${outputPath}`);
  } finally {
    if (keepStaging) {
      console.log(`(staging kept at ${staging})`);
    } else {
      await rm(staging, { recursive: true, force: true });
    }
  }
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
