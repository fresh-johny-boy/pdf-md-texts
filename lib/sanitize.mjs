import { unified } from 'unified';
import remarkParse from 'remark-parse';
import remarkStringify from 'remark-stringify';
import remarkFrontmatter from 'remark-frontmatter';
import remarkGfm from 'remark-gfm';
import remarkNormalizeHeadings from 'remark-normalize-headings';
import remarkSqueezeParagraphs from 'remark-squeeze-paragraphs';
import remarkSmartypants from 'remark-smartypants';
import { visit, SKIP } from 'unist-util-visit';

// Strip raw HTML nodes (block and inline) from mdast. AI agents often leave
// stray <div>, <span>, and HTML comments in their output; they have no place
// in a clean typeset document.
function remarkStripHtml() {
  return (tree) => {
    visit(tree, (node, index, parent) => {
      if (node.type === 'html' && parent && typeof index === 'number') {
        parent.children.splice(index, 1);
        return [SKIP, index];
      }
    });
  };
}

export async function sanitize(rawMarkdown) {
  const file = await unified()
    .use(remarkParse)
    .use(remarkFrontmatter, ['yaml', 'toml'])
    .use(remarkGfm)
    .use(remarkStripHtml)
    .use(remarkNormalizeHeadings)
    .use(remarkSqueezeParagraphs)
    .use(remarkSmartypants)
    .use(remarkStringify, {
      bullet: '-',
      fences: true,
      rule: '-',
      listItemIndent: 'one',
      emphasis: '_',
      strong: '*',
    })
    .process(rawMarkdown);
  return String(file);
}
