(() => {
  const button = document.getElementById('copy-paper');
  const code = document.querySelector('#bibtex pre');
  button.onclick = async () => {
    try {
      await navigator.clipboard.writeText(code.textContent.trim());
      button.textContent = 'Copied';
    } catch {
      getSelection().selectAllChildren(code);
      button.textContent = 'Selected · copy manually';
    }
    setTimeout(() => button.textContent = 'Copy BibTeX', 2500);
  };
})();
