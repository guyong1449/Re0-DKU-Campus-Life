// A new player can choose a mode and draft a character before the engine
// arrives. Only Dart reads or writes game data. Existing libraries, storage
// restrictions and older browsers always go through the normal home screen.
window.campusFirstVisit = (async () => {
  if (!welcome.querySelector('input[name="look"]')) return null;
  const engineReady = new Promise(resolve => {
    window.addEventListener('campus-engine-ready', resolve, { once: true });
  });
  const databases = await Promise.race([
    indexedDB.databases(),
    new Promise(resolve => setTimeout(() => resolve(null), 1200))
  ]);
  if (!databases || databases.some(db => db.name === 're0-dku')) return null;

  const language = document.getElementById('welcome-language');
  language.addEventListener('click', () => {
    const root = document.documentElement;
    root.lang = root.lang === 'en' ? 'zh-CN' : 'en';
  });

  const selection = new Promise(resolve => {
    welcome.addEventListener('submit', event => {
      event.preventDefault();
      const play = event.submitter?.value !== 'saves';
      welcome.querySelector('.welcome-progress').hidden = false;
      welcome.querySelectorAll('[type="submit"]').forEach(button => button.disabled = true);
      resolve(play);
    });
  });
  welcome.hidden = false;
  document.body.classList.add('welcoming');
  await engineReady;
  // Reading or customizing a character is not a network timeout.
  clearTimeout(timeout);
  const play = await selection;
  timeout = setTimeout(loadFailed, 60000);
  // Keep edits made during the download, even after pressing Start.
  const values = new FormData(welcome);
  welcome.inert = true;
  return {
    play,
    language: document.documentElement.lang === 'en' ? 'en' : 'zh',
    weeks: Number(values.get('weeks')),
    name: values.get('student'),
    look: values.get('look')
  };
})().catch(() => {
  welcome.hidden = true;
  document.body.classList.remove('welcoming');
  return null;
});
