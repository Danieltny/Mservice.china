const menuButton = document.querySelector('.menu-toggle');
const navigation = document.querySelector('.primary-nav');

if (menuButton && navigation) {
  menuButton.addEventListener('click', () => {
    const isOpen = menuButton.getAttribute('aria-expanded') === 'true';
    menuButton.setAttribute('aria-expanded', String(!isOpen));
    menuButton.setAttribute('aria-label', isOpen ? 'Open navigation' : 'Close navigation');
    navigation.classList.toggle('is-open', !isOpen);
  });

  navigation.querySelectorAll('a').forEach((link) => {
    link.addEventListener('click', () => {
      menuButton.setAttribute('aria-expanded', 'false');
      menuButton.setAttribute('aria-label', 'Open navigation');
      navigation.classList.remove('is-open');
    });
  });
}

const year = document.querySelector('#year');
if (year) year.textContent = new Date().getFullYear();

const quoteForm = document.querySelector('#quote-form');
if (quoteForm) {
  quoteForm.addEventListener('submit', (event) => {
    event.preventDefault();
    if (!quoteForm.reportValidity()) return;

    const data = new FormData(quoteForm);
    const name = data.get('name').toString().trim();
    const business = data.get('business').toString().trim();
    const email = data.get('email').toString().trim();
    const product = data.get('product').toString().trim();
    const message = data.get('message').toString().trim();
    const subject = `Sourcing enquiry from ${name}`;
    const body = [
      `Name: ${name}`,
      business ? `Business: ${business}` : '',
      `Email: ${email}`,
      product ? `Product/category: ${product}` : '',
      '',
      message,
    ].filter((line) => line !== undefined).join('\n');

    window.location.href = `mailto:mservices.china@gmail.com?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(body)}`;
  });
}
