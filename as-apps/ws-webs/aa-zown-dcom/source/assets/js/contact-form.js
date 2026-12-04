'use strict';

(function () {

  const contForm = document.querySelector('.cont-form');
  if (!contForm) return;

  const emailInp = contForm.querySelector('[name="email"]');
  const status   = document.querySelector('.cont-status');
  const btn      = contForm.querySelector('[type="submit"]');
  if (!emailInp || !btn) return;

  import('/assets/js/email-gate.js').then(function (gate) {
    gate.initEmailGate(emailInp);

    // Drain any submissions that failed on a previous visit (offline / GAS down)
    gate.flushQueue();

    // Email history dropdown: never pre-fills; focus shows saved list, type filters, pick fills.
    import('/assets/js/email-history.js').then(function (eh) {
      eh.initEmailHistory(emailInp);
      contForm.__saveEmail = eh.saveEmail;
    });
    const msgInp = contForm.querySelector('[name="message"]');

    // Same regex the validator uses — check directly on submit so a valid email
    // typed-then-clicked fast isn't swallowed by the validator's 300ms debounce.
    const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

    function onUserEdit() {
      btn.disabled = false;
      if (status) status.textContent = '';
    }

    contForm.addEventListener('submit', async function (e) {
      e.preventDefault();

      const email   = emailInp.value.trim();
      // Message = what the user typed; if empty (or no textarea, e.g. blog gates),
      // fall back to the form's invisible data-msg tag so the sheet shows the source.
      const message = (msgInp && msgInp.value.trim()) || contForm.dataset.msg || '';

      if (!EMAIL_RE.test(email)) {
        emailInp.focus();
        if (status) status.textContent = 'Please enter a valid email.';
        return;
      }

      btn.disabled = true;
      if (status) status.textContent = 'Sending...';

      const res = await gate.captureEmail(email, message);

      if (contForm.__saveEmail) contForm.__saveEmail(email);
      if (status) status.textContent = (res && res.ok)
        ? 'Sent! Reload your Inbox or check Spam.'
        : 'Saved — we\'ll finish sending when your connection is back.';
      emailInp.removeAttribute('aria-invalid');
      ['idle','loading','valid'].forEach(function(s){ emailInp.classList.remove('evali-inp-' + s); });

      emailInp.addEventListener('input', onUserEdit, { once: true });
      if (msgInp) msgInp.addEventListener('input', onUserEdit, { once: true });
    });
  });

})();
