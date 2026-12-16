(() => {
  const desktop = matchMedia('(min-width:960px)');
  const repeat = (n, draw) => Array.from({ length: n }, (_, i) => draw(i)).join('');
  const svg = (name, box, drawing) =>
    `<svg class="${name}" viewBox="0 0 ${box}" preserveAspectRatio="none" aria-hidden="true">${drawing}</svg>`;

  function sky(east) {
    return svg('sky', '400 440', `
      <g transform="${east ? 'translate(400 50) scale(-1 1)' : 'translate(0 0)'}">
        <g fill="#fffdf1" opacity=".75">
          <path d="M-8 225h209q-18-12-44-9c-3-16-26-24-42-15-18-49-88-44-94 5l-31-1"/>
          <path d="M171 189h239v-30q-26-12-44 3c-16-27-57-26-65 7q-20-9-36 12z"/>
          <path d="M30 239h48l20 4H12zm112 0h27l-6 3h-48z"/>
        </g>
        <g fill="none" stroke="#618e7d" stroke-width="3" stroke-linecap="round">
          <path d="M133 141q10-2 17 7 4-11 15-13m5 23q7-2 12 4 3-7 10-8M111 163q7 0 10 5 3-6 8-7"/>
        </g>
      </g>`);
  }

  function willow(east) {
    const fronds = repeat(19, i => {
      const x = 5 + i * 20;
      const y = 90 - i * 6 + 24 * Math.sin(i * 1.6);
      const h = 100 - i * 4 + 24 * Math.cos(i * 2);
      return `<g transform="translate(${x} ${y}) scale(1 ${h / 100})"
        fill="${['#70a689','#86b38a','#528e79'][i % 3]}">
        <path d="M0-80Q-18 29 7 99Q-20 36 0-80"/>
        ${repeat(5, j => `<path transform="translate(${j * j * .65 - 9} ${j * 16})"
          d="M0 0q1 17-11 26Q-9 9 0 0m1 7q14 10 13 25Q5 27 1 7"/>`)}
      </g>`;
    });
    return svg('willow', '400 226', `
      <path fill="#7dae87" d="M0 147Q35 113 66 119Q95 79 123 96Q148 65 195 65Q211 28 248 40Q276 1 363 0H0Z"/>
      ${fronds}
      <path fill="#426f62" d="M0 162Q44 75 106 57Q143 55 205 19L303 0H178Q113 45 74 39L0 68Z"/>
      <path fill="${east ? '#569178' : '#649876'}" d="M0 105Q30 108 48 66Q98 69 110 33Q144 51 186 18Q244 26 260 0H0Z"/>
      <path fill="#98be85" d="M0 37q30 7 45-16Q71 29 99 0H0Z"/>
    `);
  }

  function trees(x, y, count, scale) {
    return `<g transform="translate(${x} ${y}) scale(${scale})">` + repeat(count, i => `
      <g transform="translate(${i * 28} 0) scale(1 ${.8 + .2 * Math.sin(i * 4)})">
        <path fill="${['#729f7c','#89b285','#659a80'][i % 3]}"
          d="M-6-18c-24 0-20-28-12-32 2-34 29-35 32-9 19 22 8 39-5 41Z"/>
        <path fill="#b3ca89" d="M-17-40q-7-13 7-24 7-12 17-2-16 1-12 14-10-1-12 12"/>
        <path fill="#567664" d="M-2 0v-29l-11-13 11 9 2-24 2 31 12-12L2-20 3 0"/>
      </g>`) + '</g>';
  }

  // Glass facade, deep eaves and the white colonnade along the water.
  const hall = `
    <path fill="#80a9a2" d="M0 180V74l248 27v79Z"/>
    <path fill="#d5e0cc" d="M0 111l273 13v7L0 120zM0 151l247 5v6L0 160z"/>
    ${repeat(13, i => `<path fill="#faf0d7" d="M${i*20} ${74+i*2}h6V183h-6z"/>`)}
    <path fill="#60857e" d="M0 57l278 40-27 11L0 82z"/>
    <path fill="#fff7df" d="M0 52l278 40v7L0 68z"/>
    <path fill="#afc5b8" d="M36 182V44l65 10v128Z"/>
    <path fill="#f8edd6" d="M101 54l32-7v135h-32Z"/>
    <path fill="#fff8e9" d="M36 44l38-6 59 9-32 7z"/>
    <path fill="#537d79" d="M54 180V80l29 5v95Z"/>
    <path fill="#fdf4e2" d="M0 182h321v5H0Z"/>
    ${trees(14,182,3,.78)}${trees(225,182,8,1.2)}
  `;
  const bridge = `
    ${trees(14,163,17,.78)}
    <path fill="#99bca0" d="M0 151h400v21H0z"/>
    <path fill="#688f84" d="M0 173Q179 118 400 169v21h-67Q186 127 69 190H0Z"/>
    <path fill="#f7ebcc" d="M0 166Q179 111 400 162v28h-40Q184 119 45 190H0Z"/>
    <g stroke="#678f89" stroke-width="3" fill="none">
      <path d="M0 137Q179 82 400 133"/>
      ${repeat(21, i => `<path d="M${17.9*i + .105*i*i} ${137 - 5.5*i + .265*i*i}v25"/>`)}
    </g>
    <path fill="none" stroke="#fff6d9" stroke-width="7" d="M0 163Q179 108 400 159"/>
    ${trees(335,185,4,1.6)}
  `;

  function waterfront(east) {
    const id = east ? 'campus-bridge' : 'campus-hall';
    return svg('horizon', '400 190', `<g id="${id}">
      <path fill="#bfd7b6" d="M0 92q81-49 159 0 52-48 118-13 51-35 123-6v97H0Z"/>
      <path fill="#a8c7ac" d="M0 135q60-60 122-22 92-52 163-8 76-42 115-18v66H0Z"/>
      ${east ? bridge : hall}
      <path fill="#648e76" d="M0 190v-21q41-21 56 0 28-12 51 14l38 7zm400 0v-33q-39-10-70 13-29-14-54 9l-65 11Z"/>
    </g>`) + svg('horizon reflection', '400 190', `<use href="#${id}"/>`);
  }

  function pond(east) {
    return svg('pond', '400 440', repeat(46, i => {
      const x = ((east ? 170 : 90) + 141 * i + 17*i*i) % 405;
      return `<path fill="${i%3 ? '#fffde4' : '#75b6a6'}" opacity=".64"
        d="M${x-24} ${4+i*8}l${18+i%5*5} -1.6 24 1.6-34 1.6z"/>`;
    }) + repeat(7, i => `<path fill="#fffdeb" transform="translate(${(i*93+41)%400} ${60+i*44})"
      d="M0-8Q0 0 7 0Q0 0 0 8Q0 0-7 0Q0 0 0-8"/>`));
  }

  function bank(east) {
    return svg('bank', '400 170', `
      <path fill="#7fb69a" d="M0 54Q76 28 125 81Q200 54 260 170H0Z"/>
      ${repeat(14, i => `<g transform="translate(${i*27} ${105+i*6+20*Math.cos(i*2)}) rotate(${(i%4-1)*17})" fill="${['#609b79','#438574','#8ab26e'][i%3]}">
        <path d="M0 34Q-45 20-51-44Q-17-42 0 7Q-17-64 12-83Q32-43 8-4Q28-38 53-38Q43 15 0 34"/>
        <path fill="none" stroke="#d6e294" opacity=".53" stroke-width="2" d="M0 28L-36-27M1 23L10-63M1 29L38-26"/>
      </g>`)}
      ${repeat(8, i => `<g transform="translate(${18+i*34} ${88+i*9+22*Math.sin(i*4)}) scale(${.55+i%3*.26})">
        <path fill="${east ? '#f9dab3' : '#fff7dc'}" d="M0 0c-22 7-19-16-5-6-11-15 11-17 8 0 10-14 22 4 5 6 17 8-1 21-5 5-6 17-20 2-3-5"/>
        <circle r="4" fill="#efb057"/>
      </g>`)}
    `);
  }

  const duck = `<button class="duck" aria-label="逗逗小鸭">${svg('', '100 80', `
    <ellipse cx="48" cy="58" rx="43" ry="6" fill="#71a996" opacity=".6"/>
    <g class="bird">
      <path fill="#fef8de" stroke="#987956" stroke-width="2" d="M16 43q-4-11 6-6 13 5 27-2C41 7 81 5 80 30Q79 65 36 56Q19 53 16 43Z"/>
      <path fill="#ecd69e" d="M23 40q12 5 27 0c9 6-18 19-27 0"/>
      <path fill="#ed9f42" d="M78 29l15 4q-4 6-16 3Z"/>
      <circle cx="70" cy="28" r="2.4" fill="#51483d"/>
      <ellipse cx="65" cy="34" rx="4" ry="2" fill="#f6b79b"/>
    </g>
    <path stroke="#fffce0" stroke-width="3" stroke-linecap="round" d="M3 56h29m24 0h32M31 64h35"/>
    <path class="splash" stroke="#fffce0" stroke-linecap="round" stroke-width="4" d="M72 36l3-10m8 15 9-8m-72 8-8-8M34 31l-4-10"/>
  `)}</button>`;
  const cat = svg('pier','300 50',`
    <path fill="#719d8b" opacity=".6" d="M0 12h300v22H55Z"/>
    <path stroke="#896e55" stroke-width="15" d="M38 12v31m203-31v31"/>
    <path fill="#b78e68" d="M0 0h300v20H0Z"/>
    <path fill="#ebce98" d="M0 0h300v10H0Z"/>
    <path stroke="#926c54" stroke-width="2" d="M55 0v20M120 0v20M185 0v20M250 0v20"/>
  `) + `<button class="cat" aria-label="摸摸小猫">${svg('','100 95',`
    <g class="kitten" stroke="#805f47" stroke-width="2" stroke-linejoin="round">
      <path class="tail" fill="#eaa760" d="M56 78Q88 84 81 60C80 48 94 48 94 62Q94 89 59 88Z"/>
      <path fill="#efb06e" d="M24 87q-7-36 19-37 30-2 27 37Z"/>
      <path fill="#fff4db" stroke="none" d="M30 87q-1-23 13-23 12 0 14 23Z"/>
      <path fill="#efb06e" d="M14 46L17 18 34 30Q41 28 52 30L70 17 72 46C80 78 5 77 14 46Z"/>
      <path fill="#fff4db" stroke="none" d="M23 61Q39 60 39 40H46Q46 59 63 61Q44 74 23 61"/>
      <path fill="#c58149" stroke="none" d="M30 32l6-1-1 9zm10-1h6l-3 9zm10 0 6 1-5 8Z"/>
      <g class="eye" fill="#483d38" stroke="none">
        <circle cx="29" cy="48" r="3"/><circle cx="56" cy="48" r="3"/>
      </g>
      <path class="eye-shut" fill="none" d="M23 48q5 6 11 0m16 0q6 6 11 0"/>
      <path fill="none" d="M40 51l3 2 3-2m-3 2q-3 7-7 2m7-2q3 7 7 2M19 53L6 50m13 7L7 59m59-6 14-3m-14 7 14 2"/>
      <path fill="#fff4db" d="M25 88q-1-12 14-6l1 6Zm20 0q0-12 15-6l1 6Z"/>
    </g>
    <path class="love" fill="#d36c60" d="M43 25C15 9 38 2 43 13C50 1 70 10 43 25"/>
  `)}</button>`;

  function sync() {
    if (!desktop.matches) {
      document.querySelectorAll('.campus-side').forEach(side => side.remove());
      return;
    }
    for (const east of [false, true]) {
      const side = document.createElement('div');
      side.className = east ? 'campus-side east' : 'campus-side';
      side.innerHTML = sky(east) + waterfront(east) + pond(east) + willow(east)
        + bank(east) + (east ? cat : duck);
      const pet = side.querySelector('button');
      pet.addEventListener('click', () => {
        if (pet.classList.contains('playing')) return;
        pet.classList.add('playing');
        setTimeout(() => pet.classList.remove('playing'), 1140);
      });
      document.body.append(side);
    }
  }
  desktop.addEventListener('change', sync);
  sync();
})();
