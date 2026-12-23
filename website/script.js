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

const day = $('.day'), stage = $('.stage'), sky = $('.sky'), sun = $('.sun'), head = $('.head'), stars = $('.stars');
const picker = $('.picker'), phrase = $('.phrase'), save = $('#save'), themeColor = $('meta[name=theme-color]');
const scenes = $$('.scene');

/* The landscape. Every list has one value for each scene, and scrolling mixes the two values beside it:
   dawn, disaster, normal day, best day, night. A pair of lists is for a wide stage and for a tall one.
   Places are parts of the stage; heights of the ground count from its bottom. */
const NIGHT = scenes.length - 1;
// The night stays a little longer before the page moves on.
const LENGTH = NIGHT + .25;
const [RED, EMBER, ORANGE, , YELLOW, LIME, GREEN, SKY, BLUE, PURPLE, PINK] = MOODS.map(mood => mood.color);
const WHITE = '#ffffff', BLACK = '#000000';

// A ground through the given heights, with soft hills or sharp rocks between them.
const through = (heights, bend = ease) => x => {
  const at = x * (heights.length - 1), i = Math.min(Math.floor(at), heights.length - 2);
  return mix(heights[i], heights[i + 1], bend(at - i));
};
const rocks = heights => through(heights, x => x);
const domes = (low, rise, count, shift) => x => low + rise * Math.abs(Math.sin(Math.PI * (x * count + shift)));

// A day has the color of its mood in the app.
const SKIES = [PINK, ...scenes.slice(1, NIGHT).map(scene => MOODS[scene.dataset.mood].color), BLACK];
const GROUND = {
  color: [GREEN, BLACK, GREEN, LIME, GREEN],
  shape: [
    through([.2, .285, .21, .2, .225, .2]),
    rocks([.25, .15, .24, .13, .21, .14, .25, .13, .2, .14, .27, .15, .22]),
    through([.2, .212, .2]),
    domes(.15, .08, 3, .2),
    through([.03, .055, 0, -.03, -.03, -.03]),
  ],
};
// These hills only rise for two of the days, so they have one color on the way up and down.
const BEHIND = {
  color: [EMBER, EMBER, PURPLE, PURPLE],
  shape: [
    through([.1, .1]),
    rocks([.2, .3, .2, .27, .18, .3, .22, .33, .2, .36, .22, .3, .2]),
    through([.1, .1]),
    domes(.16, .12, 2, .62),
    through([-.05, -.05]),
  ],
};
const GROUND_FACE = [6, 2, 5, 9];
const SUN = {
  body: [10, 0, 10, 10, 10],
  face: [6, 0, 5, 10, 10],
  size: [1, .85, .85, .82, .82],
  place: [
    [[.78, .66], [.8, .28], [.84, .32], [.8, .65], [.8, 1.3]],
    [[.85, .67], [.64, .53], [.64, .56], [.5, .6], [.5, 1.3]],
  ],
};
const STORM = [0, 1, 0, 0, 0];
const JOY = [0, 0, 0, 1, 0];
const CLOUDS = [
  {
    face: [6, 1, 4, 9, 9], size: [.6, 1.25, .8, .7, .7],
    place: [
      [[.66, .13], [.67, .37], [.65, .17], [.63, .13], [-.2, .1]],
      [[1.2, .2], [.3, .52], [.2, .5], [.13, .51], [-.3, .4]],
    ],
  },
  {
    face: [4, 2, 4, 10, 9], size: [.8, 1.1, .8, .8, .8],
    place: [
      [[1.2, .2], [.93, .17], [1.2, .2], [.95, .16], [1.2, .1]],
      [[1.3, .3], [.92, .46], [1.3, .4], [.9, .48], [1.3, .4]],
    ],
  },
];
// `size` and `height` count in blooms. A tall stage has room for fewer flowers.
const FLOWERS = [
  { x: [.46, .48], color: WHITE, face: [8, 2, 5, 8], size: [.9, .85, 1, 1.05, 0], height: [.35, 1.15, .8, .85, 0] },
  { x: [.55, .58], color: ORANGE, face: [9, 1, 5, 9], size: [0, 0, 1, 1.1, 0], tallSize: [0, 0, 0, .8, 0], height: [0, 0, .8, .4, 0] },
  { x: [.64, .67], color: SKY, face: [9, 1, 5, 10], size: [1.35, 1.1, 1, 1.5, 0], tallSize: [1, 1.1, 1, 1.2, 0], height: [.6, 1.5, .8, 1.9, 0] },
  { x: [.73, .76], color: RED, face: [9, 3, 5, 9], size: [0, 0, 1, .8, 0], tallSize: [0, 0, 0, .8, 0], height: [0, 0, .8, .15, 0] },
  { x: [.82, .97], color: WHITE, face: [9, 3, 5, 8], size: [0, 0, 1, .85, 0], tallSize: [0, 0, 0, .8, 0], height: [0, 0, .8, .05, 0] },
  { x: [.91, .86], color: PURPLE, face: [5, 0, 5, 10], size: [1, 1, 1, 1.45, 0], height: [.6, 1.4, .8, 2.3, 0], tallHeight: [-.15, 1.4, .8, 2.3, 0] },
  { x: [.36, .34], color: YELLOW, face: [9, 3, 5, 10], size: [0, 0, 0, 1, 0], height: [0, 0, 0, .55, 0] },
  { x: [.04, .06], color: BLUE, face: [9, 3, 5, 9], size: [0, 0, 0, 1, 0], height: [0, 0, 0, .7, 0] },
];
const WILT = STORM;

// Where the page is: the scene before, and how much of the next one shows.
let from = 0, amount = 0;
const now = list => mix(list[from], list[from + 1], amount);
const nowColor = list => blend(list[from], list[from + 1], amount);
const nowPlace = pair => [0, 1].map(axis => now(pair[size.tall ? 1 : 0].map(place => place[axis])));
const levelAt = (layer, x) => mix(layer.shape[from](x), layer.shape[from + 1](x), amount);

// The faces of one character for all scenes, each with its middle at the given place.
const facesAt = (x, y, moods) => [...new Set(moods)].map(mood => {
  const [left, top] = MOODS[mood].corner, shown = moods.flatMap((one, i) => one === mood ? i : []).join('');
  return `<g class="face" data-scenes="${shown}" transform="translate(${x - left - 26} ${y - top - 26})">${MOODS[mood].face}</g>`;
}).join('');

scenes.slice(1, NIGHT).forEach(scene => { scene.querySelector('h2').textContent = MOODS[scene.dataset.mood].phrase; });
$$('[data-character]').forEach(place => { place.innerHTML = character(Number(place.dataset.character), place.dataset.body); });
head.innerHTML = svg('<g class="rays"></g>', { body: 'inherit' })
  + MOODS.map(mood => svg(mood.face, { body: 'inherit', name: 'face' })).join('');
const rays = $('.rays'), sunFaces = $$('.sun .face');

const land = $('.land');
land.innerHTML = `<path class="behind"/><path class="ground"/><g class="ground-face">${facesAt(0, 0, GROUND_FACE)}</g>`
  + FLOWERS.map(({ color, face }, i) => `<g class="flower"><g class="sway" style="--i: ${i}"><path class="stem"/>`
    + `<g class="bloom" style="--body: ${color}">${MOODS[9].body}${facesAt(50, 50, face)}</g></g></g>`).join('');
const behind = $('.behind'), ground = $('.ground'), groundFace = $('.ground-face');
$$('.flower').forEach((element, i) => {
  Object.assign(FLOWERS[i], { element, stem: element.querySelector('.stem'), bloom: element.querySelector('.bloom') });
});

const BOLT = `<svg class="bolt" viewBox="0 0 40 70"><path fill="${YELLOW}" stroke="${YELLOW}" stroke-width="5" d="M22 4L6 38H18L13 66L35 27H22L29 4Z"/></svg>`;
$('.clouds').innerHTML = CLOUDS.map(({ face }, i) =>
  `<div class="cloud">${svg(MOODS[4].body + facesAt(50, 54, face), { body: 'inherit' })}${i ? '' : BOLT}</div>`).join('');
$$('.cloud').forEach((element, i) => { CLOUDS[i].element = element; });

const rainbow = $('.rainbow');
rainbow.innerHTML = [RED, ORANGE, YELLOW, GREEN, SKY, BLUE, PURPLE].map(color => `<path stroke="${color}" pathLength="1"/>`).join('');

// Always the same drops, confetti and stars.
let seed = 7;
const next = () => (seed = seed * 16807 % 2147483647) / 2147483647;
const scatter = (count, draw) => Array.from({ length: count }, (_, i) => draw(i)).join('');
const falling = (seconds, more = '') =>
  `left: ${(next() * 100).toFixed(1)}%; --y: ${(next() * 90).toFixed(1)}vh; --turn: ${Math.round(next() * 360)}deg; animation-duration: ${seconds.toFixed(2)}s; animation-delay: ${(-next() * seconds).toFixed(2)}s; ${more}`;
const rain = $('.rain'), confetti = $('.confetti');
rain.innerHTML = scatter(60, () => `<i style="${falling(.8 + next() * .5)}"></i>`);
confetti.innerHTML = scatter(44, i => `<i style="${falling(5 + next() * 5, `background: ${[RED, YELLOW, WHITE, BLUE, LIME, PURPLE][i % 6]}`)}"></i>`);
// Stars at both sides, so none is behind the words.
stars.innerHTML = scatter(46, () => {
  const side = next() * 46;
  return `<i style="left: ${next() < .5 ? side * .5 : 100 - side * .5}%; top: ${next() * 78}%; scale: ${.5 + next()}"></i>`;
});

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
  const width = stage.clientWidth, height = stage.clientHeight, tall = width < height * 1.1;
  size = { width, height, tall };
  size.sun = tall ? Math.min(height * .25, width * .5) : Math.min(height * .36, width * .3);
  size.cloud = tall ? Math.min(width * .27, height * .15) : height * .24;
  size.bloom = tall ? Math.min(width * .15, height * .085) : height * .13;
  // The moon fills what is left between the question and the picker.
  const top = scenes[NIGHT].querySelector('h2').getBoundingClientRect().bottom - stage.getBoundingClientRect().top;
  const bottom = picker.getBoundingClientRect().top - stage.getBoundingClientRect().top;
  size.moon = Math.min(bottom - top - 32, height * .36, width * .62);
  size.moonY = (top + bottom) / 2;

  const x = width * (tall ? .5 : .8), y = height * .82, radius = tall ? Math.min(width * .48, height * .34) : Math.min(height * .54, width * .32);
  const band = radius * .052;
  [...rainbow.children].forEach((path, i) => {
    const r = radius - band * i;
    path.setAttribute('d', `M${x - r} ${y}A${r} ${r} 0 0 1 ${x + r} ${y}`);
    path.setAttribute('stroke-width', band + 1);
  });
}

function placeSun(night) {
  const { width, height } = size;
  const isMoon = night > .5;
  const place = nowPlace(SUN.place).map((part, axis) => part * (axis ? height : width));
  let [x, y] = place, side = size.sun * now(SUN.size);
  if (isMoon) {
    side = Math.max(size.moon, 0);
    x = width / 2;
    y = mix(-.3 * height, size.moonY, ease((night - .5) * 2));
  }
  const nearest = Math.round(time), body = isMoon ? mood : SUN.body[nearest], face = isMoon ? mood : SUN.face[nearest];
  if (rays.dataset.mood !== String(body)) {
    rays.dataset.mood = body;
    rays.innerHTML = MOODS[body].body;
  }
  head.style.setProperty('--body', isMoon ? MOODS[mood].color : YELLOW);
  rays.style.transform = isMoon ? '' : `rotate(${time * 72}deg)`;
  Object.assign(sun.style, {
    width: `${side}px`, height: `${side}px`, zIndex: isMoon ? 6 : 2,
    visibility: side < 64 ? 'hidden' : '', transform: `translate(${x - side / 2}px, ${y - side / 2}px)`,
  });
  sunFaces.forEach((element, i) => element.classList.toggle('on', i === face));
  return place;
}

// The next sky spreads from the sun. Returns whether it has reached the top of the page.
function spreadSky([x, y]) {
  const { width, height } = size;
  const spread = ease(clamp((time - from - .1) / .5, 0, 1));
  const radius = spread * 1.02 * Math.hypot(Math.max(x, width - x), Math.max(y, height - y));
  stage.style.background = SKIES[from];
  sky.style.background = SKIES[from + 1];
  sky.style.clipPath = `circle(${radius}px at ${x}px ${y}px)`;
  const arrived = radius > Math.hypot(x - width * .2, y);
  const top = SKIES[from + (arrived ? 1 : 0)];
  if (themeColor.content !== top) themeColor.content = top;
  return arrived;
}

function placeLand() {
  const { width, height, bloom } = size;
  const outline = layer => {
    let line = `M-20 ${height + 20}`;
    for (let i = 0; i <= 96; i++) {
      const y = (height * (1 - levelAt(layer, i / 96))).toFixed(1);
      if (!i) line += `L-20 ${y}`;
      line += `L${(width * i / 96).toFixed(1)} ${y}`;
      if (i === 96) line += `L${width + 20} ${y}`;
    }
    return `${line}V${height + 20}Z`;
  };
  behind.setAttribute('d', outline(BEHIND));
  behind.style.color = BEHIND.color[from];
  ground.setAttribute('d', outline(GROUND));
  ground.style.color = nowColor(GROUND.color);

  const faceX = size.tall ? .2 : .17;
  const faceY = height * (1 - levelAt(GROUND, faceX) * .52), scale = Math.min(height * .3, 200) / 100;
  groundFace.setAttribute('transform', `translate(${width * faceX} ${faceY}) scale(${scale})`);
  groundFace.style.setProperty('--face', nowColor([BLACK, WHITE, BLACK, BLACK, BLACK]));

  const wilt = now(WILT);
  FLOWERS.forEach(({ x: places, size: sizes, tallSize = sizes, height: heights, tallHeight = heights, element, stem, bloom: flower }) => {
    const x = places[size.tall ? 1 : 0], wide = now(size.tall ? tallSize : sizes) * bloom, level = levelAt(GROUND, x) * height;
    element.style.display = wide < 2 ? 'none' : '';
    // The stem starts inside the ground, so the flower grows out of it. The storm bends it to the left.
    const root = Math.max(level * .55, 0), rise = now(size.tall ? tallHeight : heights) * bloom;
    const tipX = -wilt * rise * .75, tipY = -root - rise * (1 - .5 * wilt);
    element.setAttribute('transform', `translate(${width * x} ${height - level + root})`);
    stem.setAttribute('d', `M0 0C0 ${-(root + rise) * .6} ${tipX * .9} ${-root - rise * (1 + .5 * wilt)} ${tipX} ${tipY}`);
    flower.setAttribute('transform', `translate(${tipX} ${tipY}) rotate(${-wilt * 40}) scale(${wide / 100}) translate(-50 -50)`);
  });
}

function placeWeather() {
  const { width, height } = size;
  const storm = now(STORM), joy = now(JOY);
  CLOUDS.forEach(({ element, size: sizes, place }) => {
    const side = size.cloud * now(sizes), [x, y] = nowPlace(place);
    Object.assign(element.style, {
      width: `${side}px`, height: `${side}px`, transform: `translate(${x * width - side / 2}px, ${y * height - side / 2}px)`,
    });
    element.style.setProperty('--body', blend(WHITE, BLACK, storm));
    element.style.setProperty('--face', blend(BLACK, WHITE, storm));
  });
  for (const [element, strength] of [[rain, storm], [$('.bolt'), storm], [confetti, joy], [rainbow, Math.min(joy * 4, 1)]]) {
    element.style.opacity = strength;
    element.style.display = strength ? '' : 'none';
  }
  [...rainbow.children].forEach((path, i) => {
    path.style.strokeDashoffset = 1 - clamp(joy * 1.6 - i * .1, 0, 1);
  });
}

let shown = -1;
function paint() {
  const { height } = size;
  const nearest = Math.round(time), night = clamp(time - NIGHT + 1, 0, 1);
  from = Math.min(Math.floor(time), NIGHT - 1);
  amount = ease(clamp((time - from - .1) / .8, 0, 1));

  scenes.forEach((scene, i) => {
    const away = time - i;
    scene.style.opacity = clamp(1.55 - Math.abs(away) * 3.4, 0, 1);
    if (i > 0 && i < NIGHT) scene.style.transform = `translateY(${-away * height * .16}px)`;
  });
  if (shown !== nearest) {
    shown = nearest;
    stage.dataset.scene = nearest;
    scenes.forEach((scene, i) => scene.classList.toggle('on', i === nearest));
    $$('[data-scenes]').forEach(face => face.classList.toggle('on', face.dataset.scenes.includes(nearest)));
  }

  const arrived = spreadSky(placeSun(night));
  stage.classList.toggle('dark', from + (arrived ? 1 : 0) === NIGHT);
  placeLand();
  placeWeather();
  stars.style.opacity = clamp((night - .5) * 2, 0, 1);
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
