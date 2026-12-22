// The app's App Store address. While it is empty, the page says that the app is coming soon.
const APP_STORE_URL = '';

const $ = selector => document.querySelector(selector);
const $$ = selector => [...document.querySelectorAll(selector)];
const clamp = (value, low, high) => Math.min(Math.max(value, low), high);
const mix = (a, b, amount) => a + (b - a) * amount;
const ease = x => x * x * (3 - 2 * x);
const stillness = matchMedia('(prefers-reduced-motion: reduce)');

const channels = hex => [1, 3, 5].map(at => parseInt(hex.slice(at, at + 2), 16));
function blend(from, to, amount) {
  const end = channels(to);
  return `rgb(${channels(from).map((value, i) => Math.round(mix(value, end[i], amount))).join(', ')})`;
}

const svg = (content, { box = '0 0 100 100', body = '#fff', name = '' } = {}) =>
  `<svg class="character ${name}" viewBox="${box}" style="--body: ${body}" aria-hidden="true">${content}</svg>`;
const character = (mood, body = MOODS[mood].color, face = mood) => svg(MOODS[mood].body + MOODS[face].face, { body });
const closeFace = mood => svg(MOODS[mood].face, { body: MOODS[mood].color, box: `${MOODS[mood].corner.join(' ')} 52 52` });

// What each scene looks like, from dawn to night. `sun` is its middle as a part of the stage, wide and tall.
const YELLOW = MOODS[4].color;
const SCENES = [
  { sky: MOODS[10].color, face: 6, sun: [[.78, .66], [.72, .68]] },
  { sun: [[.2, .29], [.3, .25]] },
  { sun: [[.82, .27], [.68, .24]] },
  { sun: [[.82, .3], [.66, .25]] },
  { sun: [[.8, .33], [.68, .26]] },
  { sun: [[.78, .35], [.64, .25]] },
  { sky: '#000000', sun: [[.76, 1.25], [.62, 1.25]] },
];
const NIGHT = SCENES.length - 1;
// The night stays a little longer before the page moves on.
const LENGTH = NIGHT + .25;

const day = $('.day'), stage = $('.stage'), sun = $('.sun'), head = $('.head'), land = $('.land'), stars = $('.stars');
const picker = $('.picker'), phrase = $('.phrase'), save = $('#save'), themeColor = $('meta[name=theme-color]');
const scenes = $$('.scene'), clouds = $$('.cloud');

// A moment takes its title, its sky and the face of its sun from one mood of the app.
scenes.forEach((scene, i) => {
  if (!scene.dataset.mood) return;
  const { phrase, color } = MOODS[scene.dataset.mood];
  scene.querySelector('h2').textContent = phrase;
  Object.assign(SCENES[i], { sky: color, face: Number(scene.dataset.mood) });
});

$$('[data-character]').forEach(place => { place.innerHTML = character(Number(place.dataset.character), place.dataset.body); });
$('.calm').innerHTML = svg(MOODS[6].face);
clouds[0].innerHTML = character(4, '#fff');
clouds[1].innerHTML = character(4, '#fff', 6);
head.innerHTML = svg('<g class="rays"></g>', { body: 'inherit' })
  + MOODS.map(mood => svg(mood.face, { body: 'inherit', name: 'face' })).join('');
const rays = $('.rays'), faces = $$('.sun .face');

[
  { x: '43%', y: '42%', size: '7.5vw', color: '#fff', face: 8 },
  { x: '56%', y: '43%', size: '11.5vw', color: MOODS[7].color, face: 9 },
  { x: '91%', y: '54%', size: '8.5vw', color: YELLOW, face: 5 },
].forEach(({ x, y, size, color, face }) => {
  land.insertAdjacentHTML('beforeend',
    `<div class="flower" style="--x: ${x}; --y: ${y}; --size: ${size}">${character(9, color, face)}</div>`);
});
const flowers = $$('.flower');

// Stars at both sides, so none is behind the words. Always the same sky.
let seed = 7;
const next = () => (seed = seed * 16807 % 2147483647) / 2147483647;
stars.innerHTML = Array.from({ length: 46 }, () => {
  const side = next() * 46;
  return `<i style="left: ${next() < .5 ? side * .5 : 100 - side * .5}%; top: ${next() * 78}%; scale: ${.5 + next()}"></i>`;
}).join('');

if (APP_STORE_URL) {
  $$('[data-store]').forEach(button => {
    button.href = APP_STORE_URL;
    button.textContent = button.dataset.store;
    button.hidden = false;
  });
}

let mood = 5;
let time = 0;
let size = {};

function measure() {
  const width = stage.clientWidth, height = stage.clientHeight;
  size = { width, height, tall: width < height * 1.1 };
  // The moon fills what is left between the question and the picker.
  const top = scenes[NIGHT].querySelector('h2').getBoundingClientRect().bottom - stage.getBoundingClientRect().top;
  const bottom = picker.getBoundingClientRect().top - stage.getBoundingClientRect().top;
  size.moon = Math.min(bottom - top - 32, height * .36, width * .62);
  size.moonY = (top + bottom) / 2;
}

function placeSun(night) {
  const { width, height, tall } = size;
  const isMoon = night > .5;
  let x, y, side;
  if (isMoon) {
    side = Math.max(size.moon, 0);
    x = width / 2;
    y = mix(-.3 * height, size.moonY, ease((night - .5) * 2));
  } else {
    const from = Math.min(Math.floor(time), NIGHT - 1), amount = ease(time - from), way = tall ? 1 : 0;
    const [a, b] = [SCENES[from].sun[way], SCENES[from + 1].sun[way]];
    side = tall ? Math.min(height * .25, width * .5) : Math.min(height * .36, width * .3);
    x = mix(a[0], b[0], amount) * width;
    y = mix(a[1], b[1], amount) * height;
  }
  const body = isMoon ? mood : 10;
  if (rays.dataset.mood !== String(body)) {
    rays.dataset.mood = body;
    rays.innerHTML = MOODS[body].body;
  }
  head.style.setProperty('--body', isMoon ? MOODS[mood].color : YELLOW);
  rays.style.transform = isMoon ? '' : `rotate(${time * 360 / 7}deg)`;
  Object.assign(sun.style, {
    width: `${side}px`, height: `${side}px`, zIndex: isMoon ? 6 : 2, pointerEvents: 'none',
    visibility: side < 64 ? 'hidden' : '', transform: `translate(${x - side / 2}px, ${y - side / 2}px)`,
  });
  const face = isMoon ? mood : (SCENES[Math.round(time)].face ?? SCENES[NIGHT - 1].face);
  faces.forEach((element, i) => element.classList.toggle('on', i === face));
}

function paint() {
  const { width, height, tall } = size;
  const from = Math.min(Math.floor(time), NIGHT - 1), nearest = Math.round(time), night = clamp(time - NIGHT + 1, 0, 1);
  const sky = blend(SCENES[from].sky, SCENES[from + 1].sky, ease(clamp((time - from - .2) / .6, 0, 1)));
  stage.style.background = sky;
  if (themeColor.content !== sky) themeColor.content = sky;
  stage.classList.toggle('dark', night > .55);
  stage.classList.toggle('crying', nearest === 3);
  stage.classList.toggle('furious', nearest === 4);

  scenes.forEach((scene, i) => {
    const away = time - i;
    scene.style.opacity = clamp(1.55 - Math.abs(away) * 3.4, 0, 1);
    scene.classList.toggle('on', i === nearest);
    if (i > 0 && i < NIGHT) scene.style.transform = `translateY(${-away * height * .16}px)`;
  });

  placeSun(night);
  const drift = (start, end, until) => mix(start, end, clamp(time / until, 0, 1)) * width;
  clouds[0].style.transform = `translate(${drift(1.02, -.34, tall ? 3.4 : 4.6)}px, ${height * (tall ? .12 : .07)}px)`;
  clouds[1].style.transform = `translate(${drift(tall ? 1.05 : .62, -.3, tall ? 2.2 : 3.4)}px, ${height * (tall ? .13 : .09)}px)`;
  stars.style.opacity = clamp((night - .5) * 2, 0, 1);
  land.style.transform = `translateY(${night * 78}%)`;
  flowers.forEach((flower, i) => { flower.style.transform = `rotate(${Math.sin(time * 2 + i) * 5}deg) scale(${1 - night})`; });
}

// The day follows the scroll position a little behind it and rests once it is there.
let frame = 0;
function follow() {
  const reached = clamp(scrollY / (day.offsetHeight - stage.clientHeight) * LENGTH, 0, NIGHT);
  const goal = stillness.matches ? Math.round(reached) : reached;
  time = stillness.matches || Math.abs(goal - time) < .001 ? goal : mix(time, goal, .16);
  paint();
  frame = time === goal ? 0 : requestAnimationFrame(follow);
}
const wake = () => { frame ||= requestAnimationFrame(follow); };
const refresh = () => { measure(); wake(); };

const scrollToScene = i => scrollTo({
  top: (day.offsetHeight - stage.clientHeight) * i / LENGTH, behavior: stillness.matches ? 'auto' : 'smooth',
});

// The scenes lie on top of each other, so the keyboard needs the day to move to the one it reaches.
scenes.forEach((scene, i) => scene.addEventListener('focusin', () => {
  if (!scene.classList.contains('on')) scrollToScene(i);
}));

const bar = $('.bar');
Object.entries({ role: 'slider', tabindex: 0, 'aria-label': 'How the day was', 'aria-valuemin': 0, 'aria-valuemax': 10 })
  .forEach(([name, value]) => bar.setAttribute(name, value));
bar.innerHTML = MOODS.map((one, i) => `<span style="background: ${one.color}">${closeFace(i)}</span>`).join('');

function choose(value) {
  mood = clamp(value, 0, MOODS.length - 1);
  [...bar.children].forEach((capsule, i) => capsule.classList.toggle('on', i === mood));
  bar.setAttribute('aria-valuenow', mood);
  bar.setAttribute('aria-valuetext', MOODS[mood].phrase);
  phrase.textContent = MOODS[mood].phrase;
  save.textContent = 'Save day';
  wake();
}

// The same rule as MoodBar.swift: each half of a gap belongs to the color beside it.
function chooseAt(clientX) {
  const area = bar.getBoundingClientRect(), gap = 4, others = MOODS.length - 1;
  const wide = parseFloat(getComputedStyle(bar).getPropertyValue('--wide'));
  const step = (area.width - wide - others * gap) / others + gap;
  const x = clientX - area.left, start = mood * step - gap / 2, end = start + wide + gap;
  const steps = x < start ? Math.floor((x - start) / step) : x >= end ? Math.floor((x - end) / step) + 1 : 0;
  if (steps) choose(mood + steps);
}

bar.addEventListener('pointerdown', event => { bar.setPointerCapture(event.pointerId); chooseAt(event.clientX); });
bar.addEventListener('pointermove', event => { if (event.buttons) chooseAt(event.clientX); });
bar.addEventListener('keydown', event => {
  const target = { ArrowRight: mood + 1, ArrowUp: mood + 1, ArrowLeft: mood - 1, ArrowDown: mood - 1, Home: 0, End: 10 }[event.key];
  if (target === undefined) return;
  event.preventDefault();
  choose(target);
});

save.addEventListener('click', () => {
  save.textContent = 'Saved. That was the whole app.';
  setTimeout(() => $('#end').scrollIntoView({ behavior: stillness.matches ? 'auto' : 'smooth' }), 900);
});
$('#start').addEventListener('click', () => scrollToScene(1));

addEventListener('scroll', wake, { passive: true });
addEventListener('resize', refresh);
stillness.addEventListener('change', wake);
document.fonts.ready.then(refresh);
choose(5);
measure();
paint();
wake();
