// Open external links in a new tab
document.addEventListener('DOMContentLoaded', function() {
  const links = document.querySelectorAll('a');
  links.forEach(link => {
    const href = link.getAttribute('href');
    // Check if link is external (starts with http/https and not same domain)
    if (href && (href.startsWith('http://') || href.startsWith('https://'))) {
      if (!href.includes(window.location.hostname)) {
        link.setAttribute('target', '_blank');
        link.setAttribute('rel', 'noopener noreferrer');
      }
    }
  });
});
