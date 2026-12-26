import { gsap } from 'gsap';

const vertexShader = `
attribute vec2 point;
uniform float amount;
uniform vec2 size;
varying vec2 at;
varying vec2 place;

FOLDS

void main() {
  at = point;
  // Square units, so the folds are not stretched.
  place = (point - 0.5) * vec2(1.0, size.y / size.x) * 2.0;
  vec3 fold = folds(place);
  vec2 flat_ = place * (1.0 - 0.42 * amount) - fold.xy * 0.09 * amount;
  float depth = (fold.z - 0.6) * 0.9 * amount;
  float turn = -0.38 * amount;
  flat_ = mat2(cos(turn), sin(turn), -sin(turn), cos(turn)) * flat_;
  vec2 screen = flat_ / vec2(1.0, size.y / size.x) / 1.3;
  gl_Position = vec4(screen.x, -screen.y, 0.0, 1.0 - depth * 0.35);
}`;

const fragmentShader = `
precision highp float;
uniform float amount;
uniform sampler2D paper;
varying vec2 at;
varying vec2 place;

FOLDS

void main() {
  vec4 color = texture2D(paper, at);
  vec3 normal = normalize(vec3(-folds(place).xy * amount * 0.6, 1.0));
  float light = dot(normal, normalize(vec3(-0.45, -0.6, 0.8))) / 0.7317;
  gl_FragColor = vec4(color.rgb * clamp(mix(1.0, light, 0.8), 0.42, 1.03), color.a);
}`;

/** Straight creases in many directions. xy is the slope and z the height. */
const foldsShader = `
vec3 crease(vec2 p, vec2 direction, float shift, float height) {
  float side = fract(dot(p, direction) + shift) - 0.5;
  // Each fold is slightly rounded, so its shade changes across it.
  float slope = clamp(side * 14.0, -1.0, 1.0) * (0.55 + abs(side));
  return vec3(direction * slope * height, abs(side) * height);
}
vec3 folds(vec2 p) {
  return crease(p, vec2(0.62, 0.35), 0.13, 0.62)
    + crease(p, vec2(-0.48, 0.71), 0.47, 0.55)
    + crease(p, vec2(1.13, -0.52), 0.71, 0.34)
    + crease(p, vec2(0.27, 1.31), 0.29, 0.30)
    + crease(p, vec2(-1.42, 0.93), 0.83, 0.20)
    + crease(p, vec2(1.71, 1.52), 0.37, 0.14)
    + crease(p, vec2(-0.55, -2.35), 0.59, 0.12);
}`;

const columns = 36;
const rows = 54;

/**
 * Smooths a crumpled copy of the receipt inside `stage`. The HTML receipt is shown instead if the
 * browser has no WebGL. Returns a function that removes the copy.
 */
export function crumple(stage: HTMLElement): () => void {
  const canvas = stage.querySelector('canvas')!;
  const receipt = stage.querySelector<HTMLElement>('[data-hero-paper] > *')!;
  const showReceipt = () => (stage.dataset.ready = 'html');
  // A new canvas each time, because a lost context cannot be used again.
  const surface = canvas.cloneNode() as HTMLCanvasElement;
  canvas.replaceWith(surface);

  const gl = surface.getContext('webgl', { antialias: true, premultipliedAlpha: true });
  const program = gl && link(gl);
  if (!gl || !program) {
    showReceipt();
    return () => delete stage.dataset.ready;
  }

  const state = { amount: 1 };
  let tween: gsap.core.Tween | undefined;
  let stopped = false;
  const amount = gl.getUniformLocation(program, 'amount');
  const size = gl.getUniformLocation(program, 'size');
  const count = mesh(gl, program);
  gl.enable(gl.BLEND);
  gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);

  const draw = () => {
    gl.viewport(0, 0, surface.width, surface.height);
    gl.clear(gl.COLOR_BUFFER_BIT);
    gl.uniform1f(amount, state.amount);
    gl.uniform2f(size, receipt.offsetWidth, receipt.offsetHeight);
    gl.drawElements(gl.TRIANGLES, count, gl.UNSIGNED_SHORT, 0);
  };
  const prepare = () => {
    const scale = Math.min(devicePixelRatio, 2);
    surface.width = Math.round(surface.clientWidth * scale);
    surface.height = Math.round(surface.clientHeight * scale);
    upload(gl, print(receipt, scale));
    draw();
  };

  const observer = new ResizeObserver(prepare);
  const onLost = () => {
    tween?.kill();
    observer.disconnect();
    showReceipt();
  };
  surface.addEventListener('webglcontextlost', onLost);
  // The receipt is drawn as an image, so its font has to be there first.
  void document.fonts.ready.then(() => {
    if (stopped) return;
    prepare();
    observer.observe(receipt);
    stage.dataset.ready = 'canvas';
    // Soft creases stay in the paper.
    tween = gsap.to(state, {
      amount: 0.05,
      duration: 1.7,
      delay: 0.15,
      ease: 'power3.inOut',
      onUpdate: draw,
    });
  });

  return () => {
    stopped = true;
    tween?.kill();
    observer.disconnect();
    surface.removeEventListener('webglcontextlost', onLost);
    gl.getExtension('WEBGL_lose_context')?.loseContext();
    delete stage.dataset.ready;
  };
}

/** Draws the text of the HTML receipt at the same places, whole lines at a time. */
function print(receipt: HTMLElement, scale: number) {
  const image = document.createElement('canvas');
  const width = receipt.offsetWidth;
  const height = receipt.offsetHeight;
  image.width = Math.round(width * scale);
  image.height = Math.round(height * scale);
  const context = image.getContext('2d')!;
  context.scale(scale, scale);

  const style = getComputedStyle(receipt);
  const tooth = 7;
  context.fillStyle = style.backgroundColor;
  context.beginPath();
  context.moveTo(0, 0);
  context.lineTo(width, 0);
  context.lineTo(width, height - tooth);
  const teeth = Math.round(width / tooth / 2) * 2;
  for (let index = teeth; index >= 0; index--) {
    context.lineTo((index / teeth) * width, index % 2 ? height : height - tooth);
  }
  context.fill();

  // offsetLeft and offsetTop ignore the transforms that scrolling adds.
  const place = (element: HTMLElement) => {
    let left = 0;
    let top = 0;
    let current: HTMLElement | null = element;
    const base = receipt.offsetParent;
    while (current && current !== base) {
      left += current.offsetLeft;
      top += current.offsetTop;
      current = current.offsetParent as HTMLElement | null;
    }
    return { left: left - receipt.offsetLeft, top: top - receipt.offsetTop };
  };

  context.direction = style.direction as CanvasDirection;
  context.textBaseline = 'middle';
  for (const element of receipt.querySelectorAll<HTMLElement>('p, span, bdi, .printed, .barcode')) {
    const { left, top } = place(element);
    const look = getComputedStyle(element);
    context.fillStyle = look.color;
    if (element.classList.contains('printed')) {
      for (let x = 0; x < element.offsetWidth; x += 8) context.fillRect(left + x, top, 4, 1);
    } else if (element.classList.contains('barcode')) {
      for (let x = 0; x < element.offsetWidth - 11; x += 13) {
        for (const [from, bar] of [
          [0, 2],
          [5, 1],
          [8, 3],
        ] as const) {
          context.fillRect(left + x + from, top, bar, element.offsetHeight);
        }
      }
    } else {
      context.font = `${look.fontWeight} ${look.fontSize} ${look.fontFamily}`;
      context.textAlign = 'center';
      context.fillText(
        element.textContent,
        left + element.offsetWidth / 2,
        top + element.offsetHeight / 2,
      );
    }
  }
  return image;
}

function link(gl: WebGLRenderingContext) {
  const program = gl.createProgram();
  for (const [type, source] of [
    [gl.VERTEX_SHADER, `precision highp float;${vertexShader}`],
    [gl.FRAGMENT_SHADER, fragmentShader],
  ] as const) {
    const shader = gl.createShader(type);
    if (!shader) return undefined;
    gl.shaderSource(shader, source.replace('FOLDS', foldsShader));
    gl.compileShader(shader);
    gl.attachShader(program, shader);
  }
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) return undefined;
  gl.useProgram(program);
  return program;
}

function mesh(gl: WebGLRenderingContext, program: WebGLProgram) {
  const points: number[] = [];
  const triangles: number[] = [];
  for (let y = 0; y <= rows; y++) {
    for (let x = 0; x <= columns; x++) {
      points.push(x / columns, y / rows);
      if (x === columns || y === rows) continue;
      const corner = y * (columns + 1) + x;
      const below = corner + columns + 1;
      triangles.push(corner, corner + 1, below, corner + 1, below + 1, below);
    }
  }
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(points), gl.STATIC_DRAW);
  gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, new Uint16Array(triangles), gl.STATIC_DRAW);
  const point = gl.getAttribLocation(program, 'point');
  gl.enableVertexAttribArray(point);
  gl.vertexAttribPointer(point, 2, gl.FLOAT, false, 0, 0);
  gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
  return triangles.length;
}

function upload(gl: WebGLRenderingContext, image: HTMLCanvasElement) {
  gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, image);
  for (const name of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) {
    gl.texParameteri(gl.TEXTURE_2D, name, gl.CLAMP_TO_EDGE);
  }
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
}
