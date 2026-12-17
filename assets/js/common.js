// Open external web links in a new tab.
for (const link of document.querySelectorAll('a[href]')) {
    if (link.protocol !== 'https:' && link.protocol !== 'http:') continue;

    if (link.hostname === window.location.hostname ||
        link.hostname === 'georgeparisis.github.io') continue;

    link.target = '_blank';
    link.relList.add('noopener');
}

$(document).ready(function() {
    $('a.abstract').click(function() {
        $(this).parent().parent()
            .find(".abstract.hidden").toggleClass('open');
    });
    $('a.bibtex').click(function() {
        $(this).parent().parent()
            .find(".bibtex.hidden").toggleClass('open');
    });
});
