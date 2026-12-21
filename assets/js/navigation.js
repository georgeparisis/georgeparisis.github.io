(() => {
        const button = document.querySelector('.iv-menu');
        const header = button.closest('header');
        const compact = matchMedia('(max-width:850px)');
        const setOpen = open => button.setAttribute('aria-expanded', String(open));
        const isOpen = () => button.getAttribute('aria-expanded') === 'true';
        setOpen(false);
        button.addEventListener('click', () => setOpen(!isOpen()));
        header.addEventListener('keydown', event => {
          if (event.key === 'Escape' && isOpen()) {
            setOpen(false);
            button.focus();
          }
        });
        document.addEventListener('click', event => {
          if (!header.contains(event.target) || event.target.closest('a')) setOpen(false);
        });
        compact.addEventListener('change', () => setOpen(false));
        window.addEventListener('pageshow', () => setOpen(false));
      })();
      document.getElementById('appearance').value = document.documentElement.dataset.appearance;
