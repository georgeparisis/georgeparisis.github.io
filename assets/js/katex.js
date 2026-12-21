for (const input of document.querySelectorAll('script[type^="math/tex"]')) {
  const displayMode = input.type.includes('display');
  const output = document.createElement(displayMode ? 'div' : 'span');
  katex.render(input.textContent, output, {displayMode, throwOnError:false});
  input.replaceWith(output);
}
