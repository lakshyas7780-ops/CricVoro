/* Build the static page shells from index.html */
const fs = require('fs');
const path = require('path');
const root = __dirname;

const source = fs.readFileSync(path.join(root, 'index.html'), 'utf8');

const pages = [
  {
    file: 'category.html',
    title: 'All Sports — CricVoro',
    desc: 'Browse every CricVoro section: cricket, IPL, football, badminton, WWE and gaming.',
    page: 'category',
    main: '<div id="category-root"></div>'
  },
  {
    file: 'article.html',
    title: 'Story — CricVoro',
    desc: 'Read the latest cricket, IPL, football and beyond from CricVoro.',
    page: 'article',
    main: '<div class="reading-progress" data-progress></div><div id="article-root"></div>'
  },
  {
    file: 'search.html',
    title: 'Search — CricVoro',
    desc: 'Search every CricVoro match report, feature and explainer.',
    page: 'search',
    main: '<div id="search-root"></div>'
  },
  {
    file: 'page.html',
    title: 'CricVoro',
    desc: 'About CricVoro, contact details, policies and photo credits.',
    page: 'page',
    main: '<div id="page-root"></div>'
  },
  {
    file: '404.html',
    title: 'Page not found — CricVoro',
    desc: 'That page is off the field.',
    page: '404',
    main: `<div class="notfound">
  <div>
    <div class="code">404</div>
    <h1>That one went over the boundary.</h1>
    <p>The page you are looking for has moved, been stumped, or never made the squad. Head back to the newsroom and pick up the action there.</p>
    <div class="actions">
      <a class="btn btn-accent" href="index.html">Back to the homepage</a>
      <a class="btn btn-ghost" href="category.html?cat=cricket">Browse cricket</a>
    </div>
  </div>
</div>`
  }
];

for (const p of pages) {
  let html = source;
  html = html.replace(/<title>[\s\S]*?<\/title>/, `<title>${p.title}</title>`);
  html = html.replace(
    /<meta name="description" content="[^"]*">/,
    `<meta name="description" content="${p.desc}">`
  );
  html = html.replace(/<body data-page="[^"]*">/, `<body data-page="${p.page}">`);
  html = html.replace(/<main id="main">[\s\S]*?<\/main>/, `<main id="main">${p.main}</main>`);
  html = html.replace(/href="#newsletter"/g, 'href="index.html#newsletter"');
  fs.writeFileSync(path.join(root, p.file), html, 'utf8');
  console.log('wrote', p.file);
}
