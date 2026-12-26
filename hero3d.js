(function () {
  "use strict";

  const CAMADAS = [
    { id: "3", titulo: "Nível 3 — Alto Nível", desc: "Escrita legível com listas, textos e funções.", codigo: 'escrever_linha("Olá, Mundo em LusoCódigo!")', cor: [0.13, 0.77, 0.37], y: 1.50, largura: 1.55 },
    { id: "2", titulo: "Nível 2 — Estruturado", desc: "Tipos explícitos e funções estruturadas.", codigo: "função fatorial(inteiro_64 n) devolve inteiro_64:", cor: [0.08, 0.72, 0.65], y: 1.00, largura: 1.66 },
    { id: "1", titulo: "Nível 1 — Montagem Portátil", desc: "Registos universais válidos em 6 arquiteturas.", codigo: "mover_valor 10 para contador", cor: [0.22, 0.74, 0.97], y: 0.50, largura: 1.77 },
    { id: "0.4", titulo: "Nível 0.4 — Montagem Luso", desc: "Ordem origem → destino com preposições.", codigo: "somar registo_contador_64 em registo_acumulador_64", cor: [0.38, 0.65, 0.98], y: 0.00, largura: 1.88 },
    { id: "0.3", titulo: "Nível 0.3 — Montagem Clássica", desc: "Instruções 1-para-1 do processador.", codigo: "mover_valor registo_acumulador_64, 0", cor: [0.51, 0.55, 0.97], y: -0.50, largura: 1.98 },
    { id: "0.2", titulo: "Nível 0.2 — Hexadecimal", desc: "Octetos reais em base 16.", codigo: "48 C7 C0 00 00 00 00  C3", cor: [0.96, 0.62, 0.04], y: -1.00, largura: 2.08 },
    { id: "0.1", titulo: "Nível 0.1 — Binário Direto", desc: "Zeros e uns lidos pela máquina.", codigo: "01001000 11000111 11000000 ...", cor: [0.90, 0.73, 0.31], y: -1.50, largura: 2.18 }
  ];

  const wrap = document.getElementById("palco-3d-wrap");
  const canvas = document.getElementById("canvas-niveis-3d");
  const elEstado = document.getElementById("estado-3d");
  const elLegTitulo = document.getElementById("legenda-3d-titulo");
  const elLegDesc = document.getElementById("legenda-3d-desc");
  const elLegCodigo = document.getElementById("legenda-3d-codigo");
  const btnExplodir = document.getElementById("btn-3d-explodir");
  const btnZoomIn = document.getElementById("btn-3d-zoom-in");
  const btnZoomOut = document.getElementById("btn-3d-zoom-out");
  const btnReset = document.getElementById("btn-3d-reset");
  const btnAlternar = document.getElementById("btn-3d-alternar");
  const btnsCamada = document.querySelectorAll("[data-camada]");

  if (!wrap || !canvas) return;

  let camadaAtiva = "3";
  let modo3dAtivo = false;
  let gl = null;
  let prog = null;
  let vbo = null;
  let ibo = null;
  let uMvpLoc = null;
  let uCorLoc = null;
  let uBrilhoLoc = null;
  let rafId = 0;
  let visivelNaTela = true;

  let yaw = 0.56;
  let pitch = 0.42;
  let zoom = 6.2;
  let explodir = 0.0;
  let targetYaw = 0.56;
  let targetPitch = 0.42;
  let targetZoom = 6.2;
  let targetExplodir = 0.0;

  let arrastando = false;
  let ultX = 0;
  let ultY = 0;

  function atualizarLegenda(id) {
    camadaAtiva = id;
    const item = CAMADAS.find(function (c) { return c.id === id; }) || CAMADAS[0];
    if (elLegTitulo) elLegTitulo.textContent = item.titulo;
    if (elLegDesc) elLegDesc.textContent = item.desc;
    if (elLegCodigo) elLegCodigo.textContent = item.codigo;
    btnsCamada.forEach(function (b) {
      b.classList.toggle("ativo", b.getAttribute("data-camada") === id);
    });
    solicitarQuadro();
  }

  function mat4Mul(a, b) {
    const out = new Float32Array(16);
    for (let c = 0; c < 4; c++) {
      for (let r = 0; r < 4; r++) {
        out[c * 4 + r] =
          a[r] * b[c * 4] +
          a[4 + r] * b[c * 4 + 1] +
          a[8 + r] * b[c * 4 + 2] +
          a[12 + r] * b[c * 4 + 3];
      }
    }
    return out;
  }

  function mat4Perspective(fov, aspect, near, far) {
    const f = 1.0 / Math.tan(fov * 0.5);
    const nf = 1.0 / (near - far);
    return new Float32Array([
      f / aspect, 0, 0, 0,
      0, f, 0, 0,
      0, 0, (far + near) * nf, -1,
      0, 0, (2 * far * near) * nf, 0
    ]);
  }

  function mat4Transform(tx, ty, tz, sx, sy, sz, rx, ry, distZ) {
    const cx = Math.cos(rx), sxr = Math.sin(rx);
    const cy = Math.cos(ry), syr = Math.sin(ry);

    const rotY = new Float32Array([
      cy, 0, -syr, 0,
      0, 1, 0, 0,
      syr, 0, cy, 0,
      0, 0, 0, 1
    ]);
    const rotX = new Float32Array([
      1, 0, 0, 0,
      0, cx, sxr, 0,
      0, -sxr, cx, 0,
      0, 0, 0, 1
    ]);
    const view = mat4Mul(
      new Float32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, -distZ, 1]),
      mat4Mul(rotX, rotY)
    );
    const model = new Float32Array([
      sx, 0, 0, 0,
      0, sy, 0, 0,
      0, 0, sz, 0,
      tx, ty, tz, 1
    ]);
    return mat4Mul(view, model);
  }

  function criarGeometriaPlaca() {
    // Placa octogonal biselada com normais por face (48 vértices, 48 triângulos)
    const verts = [];
    const idx = [];
    const lados = 8;
    const h = 0.5;
    const ang0 = Math.PI / 8;

    function pushTri(ax, ay, az, bx, by, bz, cx, cy, cz, nx, ny, nz) {
      const base = verts.length / 6;
      verts.push(ax, ay, az, nx, ny, nz, bx, by, bz, nx, ny, nz, cx, cy, cz, nx, ny, nz);
      idx.push(base, base + 1, base + 2);
    }

    for (let i = 0; i < lados; i++) {
      const a1 = ang0 + (i / lados) * Math.PI * 2;
      const a2 = ang0 + ((i + 1) / lados) * Math.PI * 2;
      const x1 = Math.cos(a1), z1 = Math.sin(a1);
      const x2 = Math.cos(a2), z2 = Math.sin(a2);

      // Topo e base
      pushTri(0, h, 0, x2, h, z2, x1, h, z1, 0, 1, 0);
      pushTri(0, -h, 0, x1, -h, z1, x2, -h, z2, 0, -1, 0);

      // Lado
      const mx = (x1 + x2) * 0.5;
      const mz = (z1 + z2) * 0.5;
      const len = Math.hypot(mx, mz) || 1;
      const nx = mx / len, nz = mz / len;
      pushTri(x1, -h, z1, x1, h, z1, x2, h, z2, nx, 0, nz);
      pushTri(x1, -h, z1, x2, h, z2, x2, -h, z2, nx, 0, nz);
    }
    return {
      vertices: new Float32Array(verts),
      indices: new Uint16Array(idx)
    };
  }

  function compilarShader(tipo, fonte) {
    const s = gl.createShader(tipo);
    gl.shaderSource(s, fonte);
    gl.compileShader(s);
    if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) {
      gl.deleteShader(s);
      return null;
    }
    return s;
  }

  function iniciarWebGL() {
    if (modo3dAtivo && gl) return true;
    gl = canvas.getContext("webgl2", { antialias: true, alpha: true }) ||
         canvas.getContext("webgl", { antialias: true, alpha: true });
    if (!gl) return false;

    const vsSrc = [
      "attribute vec3 aPos;",
      "attribute vec3 aNorm;",
      "uniform mat4 uMvp;",
      "varying vec3 vNorm;",
      "void main() {",
      "  vNorm = aNorm;",
      "  gl_Position = uMvp * vec4(aPos, 1.0);",
      "}"
    ].join("\n");

    const fsSrc = [
      "precision mediump float;",
      "varying vec3 vNorm;",
      "uniform vec3 uCor;",
      "uniform float uBrilho;",
      "void main() {",
      "  vec3 n = normalize(vNorm);",
      "  vec3 l = normalize(vec3(0.45, 0.85, 0.55));",
      "  float diff = max(dot(n, l), 0.0);",
      "  float luz = 0.42 + diff * 0.58 + uBrilho;",
      "  gl_FragColor = vec4(clamp(uCor * luz, 0.0, 1.0), 1.0);",
      "}"
    ].join("\n");

    const vs = compilarShader(gl.VERTEX_SHADER, vsSrc);
    const fs = compilarShader(gl.FRAGMENT_SHADER, fsSrc);
    if (!vs || !fs) {
      libertarWebGL();
      return false;
    }

    prog = gl.createProgram();
    gl.attachShader(prog, vs);
    gl.attachShader(prog, fs);
    gl.linkProgram(prog);
    gl.deleteShader(vs);
    gl.deleteShader(fs);
    if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) {
      libertarWebGL();
      return false;
    }

    const geom = criarGeometriaPlaca();
    vbo = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, vbo);
    gl.bufferData(gl.ARRAY_BUFFER, geom.vertices, gl.STATIC_DRAW);

    ibo = gl.createBuffer();
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, ibo);
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, geom.indices, gl.STATIC_DRAW);
    ibo.count = geom.indices.length;

    const aPos = gl.getAttribLocation(prog, "aPos");
    const aNorm = gl.getAttribLocation(prog, "aNorm");
    gl.enableVertexAttribArray(aPos);
    gl.vertexAttribPointer(aPos, 3, gl.FLOAT, false, 24, 0);
    gl.enableVertexAttribArray(aNorm);
    gl.vertexAttribPointer(aNorm, 3, gl.FLOAT, false, 24, 12);

    uMvpLoc = gl.getUniformLocation(prog, "uMvp");
    uCorLoc = gl.getUniformLocation(prog, "uCor");
    uBrilhoLoc = gl.getUniformLocation(prog, "uBrilho");

    gl.enable(gl.DEPTH_TEST);
    gl.enable(gl.CULL_FACE);

    modo3dAtivo = true;
    wrap.classList.add("modo-3d");
    if (btnAlternar) btnAlternar.textContent = "Vista 2D";
    if (elEstado) elEstado.textContent = "Arrasta para rodar · 7 níveis";
    redimensionarCanvas();
    solicitarQuadro();
    return true;
  }

  function libertarWebGL() {
    if (rafId) {
      cancelAnimationFrame(rafId);
      rafId = 0;
    }
    if (gl) {
      if (vbo) gl.deleteBuffer(vbo);
      if (ibo) gl.deleteBuffer(ibo);
      if (prog) gl.deleteProgram(prog);
    }
    vbo = null;
    ibo = null;
    prog = null;
    gl = null;
    modo3dAtivo = false;
    wrap.classList.remove("modo-3d");
  }

  function redimensionarCanvas() {
    if (!modo3dAtivo || !gl) return;
    const tetoDpr = window.innerWidth <= 720 ? 1.5 : 2.0;
    const dpr = Math.min(window.devicePixelRatio || 1, tetoDpr);
    const w = Math.max(1, Math.floor(wrap.clientWidth * dpr));
    const h = Math.max(1, Math.floor(wrap.clientHeight * dpr));
    if (canvas.width !== w || canvas.height !== h) {
      canvas.width = w;
      canvas.height = h;
      gl.viewport(0, 0, w, h);
    }
  }

  function desenharQuadro() {
    rafId = 0;
    if (!modo3dAtivo || !gl || !visivelNaTela || document.hidden) return;

    redimensionarCanvas();

    const fator = 0.16;
    yaw += (targetYaw - yaw) * fator;
    pitch += (targetPitch - pitch) * fator;
    zoom += (targetZoom - zoom) * fator;
    explodir += (targetExplodir - explodir) * fator;

    gl.clearColor(0, 0, 0, 0);
    gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    gl.useProgram(prog);

    const aspect = canvas.width / Math.max(1, canvas.height);
    const proj = mat4Perspective(0.68, aspect, 0.1, 40.0);

    for (let i = 0; i < CAMADAS.length; i++) {
      const c = CAMADAS[i];
      const ehAtiva = c.id === camadaAtiva;
      const yPos = c.y * (1.0 + explodir * 0.65);
      const zShift = ehAtiva ? 0.24 : 0.0;
      const esc = ehAtiva ? 1.07 : 1.0;

      const mv = mat4Transform(0, yPos, zShift, c.largura * esc, 0.24, c.largura * 0.62 * esc, pitch, yaw, zoom);
      const mvp = mat4Mul(proj, mv);

      gl.uniformMatrix4fv(uMvpLoc, false, mvp);
      gl.uniform3f(uCorLoc, c.cor[0], c.cor[1], c.cor[2]);
      gl.uniform1f(uBrilhoLoc, ehAtiva ? 0.22 : 0.0);
      gl.drawElements(gl.TRIANGLES, ibo.count, gl.UNSIGNED_SHORT, 0);
    }

    const falta =
      Math.abs(targetYaw - yaw) +
      Math.abs(targetPitch - pitch) +
      Math.abs(targetZoom - zoom) +
      Math.abs(targetExplodir - explodir);

    if (falta > 0.001) {
      solicitarQuadro();
    }
  }

  function solicitarQuadro() {
    if (!modo3dAtivo || !visivelNaTela || document.hidden || rafId) return;
    rafId = requestAnimationFrame(desenharQuadro);
  }

  canvas.addEventListener("pointerdown", function (ev) {
    if (!modo3dAtivo) return;
    arrastando = true;
    ultX = ev.clientX;
    ultY = ev.clientY;
    try { canvas.setPointerCapture(ev.pointerId); } catch (_) {}
  });

  canvas.addEventListener("pointermove", function (ev) {
    if (!arrastando) return;
    const dx = ev.clientX - ultX;
    const dy = ev.clientY - ultY;
    ultX = ev.clientX;
    ultY = ev.clientY;
    targetYaw += dx * 0.012;
    targetPitch = Math.max(-0.3, Math.min(1.15, targetPitch + dy * 0.01));
    solicitarQuadro();
  });

  function terminarArraste(ev) {
    if (!arrastando) return;
    arrastando = false;
    try { canvas.releasePointerCapture(ev.pointerId); } catch (_) {}
  }

  canvas.addEventListener("pointerup", terminarArraste);
  canvas.addEventListener("pointercancel", terminarArraste);

  canvas.addEventListener("webglcontextlost", function (ev) {
    ev.preventDefault();
    libertarWebGL();
    if (elEstado) elEstado.textContent = "Vista 2D ativa (WebGL indisponível)";
    if (btnAlternar) btnAlternar.textContent = "Ativar 3D";
  });

  btnsCamada.forEach(function (btn) {
    btn.addEventListener("click", function () {
      atualizarLegenda(btn.getAttribute("data-camada"));
    });
  });

  if (btnExplodir) {
    btnExplodir.addEventListener("click", function () {
      targetExplodir = targetExplodir > 0.5 ? 0.0 : 1.0;
      btnExplodir.classList.toggle("ativo", targetExplodir > 0.5);
      solicitarQuadro();
    });
  }

  if (btnZoomIn) {
    btnZoomIn.addEventListener("click", function () {
      targetZoom = Math.max(4.4, targetZoom - 0.65);
      solicitarQuadro();
    });
  }

  if (btnZoomOut) {
    btnZoomOut.addEventListener("click", function () {
      targetZoom = Math.min(9.0, targetZoom + 0.65);
      solicitarQuadro();
    });
  }

  if (btnReset) {
    btnReset.addEventListener("click", function () {
      targetYaw = 0.56;
      targetPitch = 0.42;
      targetZoom = 6.2;
      targetExplodir = 0.0;
      if (btnExplodir) btnExplodir.classList.remove("ativo");
      atualizarLegenda("3");
    });
  }

  if (btnAlternar) {
    btnAlternar.addEventListener("click", function () {
      if (modo3dAtivo) {
        libertarWebGL();
        btnAlternar.textContent = "Ativar 3D";
        if (elEstado) elEstado.textContent = "Vista 2D ativa";
      } else {
        if (!iniciarWebGL()) {
          if (elEstado) elEstado.textContent = "WebGL indisponível neste navegador — vista 2D ativa";
        }
      }
    });
  }

  document.addEventListener("visibilitychange", function () {
    if (document.hidden && rafId) {
      cancelAnimationFrame(rafId);
      rafId = 0;
    } else if (!document.hidden) {
      solicitarQuadro();
    }
  });

  if ("IntersectionObserver" in window) {
    const obs = new IntersectionObserver(function (entradas) {
      visivelNaTela = entradas[0] ? entradas[0].isIntersecting : true;
      if (visivelNaTela) solicitarQuadro();
    }, { threshold: 0.05 });
    obs.observe(wrap);
  }

  window.addEventListener("resize", function () {
    if (modo3dAtivo) solicitarQuadro();
  });
  window.addEventListener("pagehide", libertarWebGL);

  atualizarLegenda("3");

  const reduzMov = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const poupaDados = navigator.connection && navigator.connection.saveData;
  if (reduzMov || poupaDados) {
    if (elEstado) elEstado.textContent = "Vista 2D ativa (poupança de movimento/dados)";
    if (btnAlternar) btnAlternar.textContent = "Ativar 3D";
  } else {
    if (!iniciarWebGL()) {
      if (elEstado) elEstado.textContent = "WebGL indisponível — vista 2D ativa";
      if (btnAlternar) btnAlternar.textContent = "Ativar 3D";
    }
  }
})();
