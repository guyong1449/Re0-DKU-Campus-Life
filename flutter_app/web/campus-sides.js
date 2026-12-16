const notes = document.querySelectorAll('.margin-notes details');
const mobile = document.getElementById('mobile');

// The name attribute groups disclosures in browsers with native support.
for (const note of notes) {
  note.addEventListener('toggle', () => {
    if (!note.open) return;
    for (const other of notes) {
      if (other !== note) other.open = false;
    }
  });
  note.addEventListener('keydown', (event) => {
    if (event.key !== 'Escape' || mobile.open) return;
    note.open = false;
    note.querySelector('summary').focus();
  });
}

document.getElementById('scan').addEventListener('click', () => mobile.showModal());
mobile.addEventListener('click', (event) => {
  if (event.target === mobile) mobile.close();
});
