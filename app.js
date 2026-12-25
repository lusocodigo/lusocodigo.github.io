(function () {
  "use strict";

  document.documentElement.classList.add("js-anim");

  const NIVEIS = {
    "0.1": {
      ficheiro: "nivel01_soma_binario.luso",
      titulo: "Nível 0.1 — Binário Direto e Visual",
      descricao:
        "Tradução direta do código de máquina para octetos binários literais (0 e 1), com representação visual gráfica (█ e ░) para observar os dígitos binários reais.",
      pontos: [
        "Cada linha corresponde exatamente aos octetos de uma instrução.",
        "Comentários visuais mostram o padrão de 0 e 1 em blocos gráficos.",
        "Ideal para compreender como o processador lê memória e instruções."
      ],
      rodape: "Conversão direta 1-para-1 · x86_64 · Sem abstrações ocultas",
      codigo: `; Exemplo Nível 0.1 — Soma 1 + ... + 10 em binário literal
.nível 0.1
.arquitetura x86_64

01001000 11000111 11000000 00000000 00000000 00000000 00000000  ; ░█░░█░░░ ██░░░███ ...
01001000 11000111 11000001 00001010 00000000 00000000 00000000  ; ░█░░█░░░ ██░░░███ ...
01001000 00000001 11001000                                      ; ░█░░█░░░ ░░░░░░░█ ██░░█░░░
01001000 11111111 11001001                                      ; ░█░░█░░░ ████████ ██░░█░░█
01001000 10000011 11111001 00000000                             ; ░█░░█░░░ █░░░░░██ █████░░█ ░░░░░░░░
00001111 10000101 11110000 11111111 11111111 11111111           ; ░░░░████ █░░░░█░█ ████░░░░ ...
11000011                                                        ; ██░░░░██`
    },
    "0.2": {
      ficheiro: "nivel02_soma_hexadecimal.luso",
      titulo: "Nível 0.2 — Hexadecimal Direto",
      descricao:
        "Representação compacta octeto a octeto em base hexadecimal, ligada diretamente às instruções reais do Nível 0.3.",
      pontos: [
        "Mostra cada octeto exatamente como será gravado no ficheiro binário.",
        "Facilita a leitura de deslocamentos, códigos de operação e imediatos.",
        "Ponte imediata entre o binário puro (0.1) e a montagem (0.3)."
      ],
      rodape: "Base 16 literal · Correspondência exata com Nível 0.3",
      codigo: `; Exemplo Nível 0.2 — Soma 1 + 2 + ... + 10 em hexadecimal
.nível 0.2
.arquitetura x86_64

48 C7 C0 00 00 00 00  ; mover_valor registo_acumulador_64, 0
48 C7 C1 0A 00 00 00  ; mover_valor registo_contador_64, 10
48 01 C8              ; somar registo_acumulador_64, registo_contador_64
48 FF C9              ; decrementar registo_contador_64
48 83 F9 00           ; comparar registo_contador_64, 0
0F 85 F0 FF FF FF     ; saltar_se_diferente ciclo
C3                    ; retornar`
    },
    "0.3": {
      ficheiro: "nivel03_soma_nativa_x86_64.luso",
      titulo: "Nível 0.3 — Montagem Clássica (Nativa)",
      descricao:
        "Linguagem de montagem direta 1-para-1 com uma arquitetura e um modelo específico de processador, respeitando a ordem nativa e usando vírgulas.",
      pontos: [
        "Exige .arquitetura e .modelo explícitos do processador alvo.",
        "Usa apenas registos reais da máquina (ex.: registo_acumulador_64).",
        "Sem síntese automática nem registos universais."
      ],
      rodape: "Superfície única: apenas vírgulas · Ordem nativa do processador",
      codigo: `; Exemplo Nível 0.3 — Montagem clássica x86_64
.nível 0.3
.arquitetura x86_64
.modelo x86_64_generico

inicio:
    mover_valor registo_acumulador_64, 0
    mover_valor registo_contador_64, 10
ciclo:
    somar registo_acumulador_64, registo_contador_64
    decrementar registo_contador_64
    comparar registo_contador_64, 0
    saltar_se_diferente ciclo
    retornar`
    },
    "0.4": {
      ficheiro: "nivel04_soma_luso_x86_64.luso",
      titulo: "Nível 0.4 — Montagem Luso (Ordem Uniforme)",
      descricao:
        "Mantém o rigor literal 1-para-1 com o processador real, mas unifica a leitura na ordem natural origem → destino com preposições em Português.",
      pontos: [
        "Destino fica sempre no fim da instrução (origem → destino).",
        "Aceita preposições oficiais em minúsculas (para, em, com, de).",
        "Sem síntese oculta: continua fiel aos códigos de operação do modelo."
      ],
      rodape: "Ordem uniforme origem → destino · Preposições em Português",
      codigo: `; Exemplo Nível 0.4 — Montagem Luso x86_64
.nível 0.4
.arquitetura x86_64
.modelo x86_64_generico

inicio:
    mover_valor 0 para registo_acumulador_64
    mover_valor 10 para registo_contador_64
ciclo:
    somar registo_contador_64 em registo_acumulador_64
    decrementar registo_contador_64
    comparar registo_contador_64 com 0
    saltar_se_diferente ciclo
    retornar`
    },
    "1": {
      ficheiro: "nivel1_soma_portatil.luso",
      titulo: "Nível 1 — Montagem Portátil Multi-Arquitetura",
      descricao:
        "Introduz registos universais (acumulador, contador, base) e síntese automática: o mesmo programa compila para x86_64, arm64, riscv64 e avr.",
      pontos: [
        "Mesma escrita natural com preposições do Nível 0.4.",
        "Registos universais em vez de registos presos a uma arquitetura.",
        "Gera código nativo para múltiplos processadores sem alterar a fonte."
      ],
      rodape: "Portátil entre arquiteturas · Síntese controlada por perfis JSON",
      codigo: `; Exemplo Nível 1 — Soma portátil (1 + 2 + ... + 10 = 55)
.nível 1

inicio:
    mover_valor 0 para acumulador
    mover_valor 10 para contador
ciclo:
    somar contador em acumulador
    decrementar contador
    comparar contador com 0
    saltar_se_diferente ciclo
    retornar`
    },
    "2": {
      ficheiro: "nivel2_fatorial.luso",
      titulo: "Nível 2 — Linguagem Estruturada",
      descricao:
        "Tipagem estática explícita, funções com retorno tipado, controlo de fluxo natural e otimização sobre representação intermédia com blocos de montagem embutidos.",
      pontos: [
        "Tipos explícitos: inteiro_8, inteiro_16, inteiro_32, inteiro_64, decimal e booleano.",
        "Condições naturais em Português: menor_ou_igual, se, se_não, enquanto.",
        "Suporta blocos montador_início ... montador_fim quando necessário."
      ],
      rodape: "Tipagem estática · Varrimento linear de registos · Executáveis nativos",
      codigo: `; Exemplo Nível 2 — Fatorial recursivo
.nível 2

função fatorial(inteiro_64 n) devolve inteiro_64:
    se n menor_ou_igual 1:
        devolver 1
    se_não:
        devolver n * fatorial(n - 1)

função principal devolve inteiro_64:
    devolver fatorial(5)`
    },
    "3": {
      ficheiro: "nivel3_ola_mundo.luso",
      titulo: "Nível 3 — Alto Nível e Biblioteca Padrão",
      descricao:
        "Estruturas compostas, listas dinâmicas, textos, dicionários, gestão automática de memória por contagem de referências e biblioteca padrão em LusoCódigo (linguagem 100% Português).",
      pontos: [
        "Gestão automática de memória com referências fracas opcionais.",
        "Biblioteca padrão incluída (matemática, coleções, texto e formatação).",
        "Interoperabilidade com funções externas em C (externo)."
      ],
      rodape: "Alto nível · Contagem automática de referências · Biblioteca padrão",
      codigo: `; Exemplo Nível 3 — Estruturas, listas e texto
.nível 3

estrutura Pessoa:
    texto nome
    inteiro_64 idade

função principal devolve inteiro_64:
    Pessoa p = Pessoa("LusoCódigo", 1)
    lista valores = [10, 20, 12]
    texto saudação = "Olá, Mundo em " + p.nome + "!"
    escrever_linha(saudação)
    se somar_lista(valores) igual 42 e p.idade igual 1:
        devolver 0
    devolver 1`
    }
  };

  const PALAVRAS = new Set([
    "função", "devolve", "devolver", "se", "se_não", "se_não_se", "enquanto",
    "para_cada", "estrutura", "lista", "dicionário", "texto", "inteiro_64",
    "inteiro_32", "inteiro_16", "inteiro_8", "decimal", "booleano", "caractere",
    "ponteiro", "importar", "como", "menor_ou_igual", "maior_ou_igual",
    "igual", "diferente", "e", "ou", "não", "mover_valor", "somar",
    "decrementar", "comparar", "saltar_se_diferente", "retornar"
  ]);

  const PREPOSICOES = new Set([
    "para", "em", "de", "com", "por", "a", "sobre", "no", "na", "do", "da", "ao"
  ]);

  function escaparHtml(str) {
    return str
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;");
  }

  function realcarLinha(linha) {
    const idxComent = linha.indexOf(";");
    const parteCodigo = idxComent >= 0 ? linha.slice(0, idxComent) : linha;
    const parteComent = idxComent >= 0 ? linha.slice(idxComent) : "";

    const tokens = parteCodigo.split(/("[^"]*"|\.[A-Za-zÀ-ÿ0-9_]+|[A-Za-zÀ-ÿ_][A-Za-zÀ-ÿ0-9_]*|\b\d+(?:\.\d+)?\b)/g);
    const htmlCodigo = tokens
      .map(function (tok) {
        if (!tok) return "";
        if (tok.startsWith('"') && tok.endsWith('"')) {
          return '<span class="tok-texto">' + escaparHtml(tok) + "</span>";
        }
        if (tok.startsWith(".")) {
          return '<span class="tok-diretiva">' + escaparHtml(tok) + "</span>";
        }
        if (/^\d+(?:\.\d+)?$/.test(tok)) {
          return '<span class="tok-num">' + escaparHtml(tok) + "</span>";
        }
        if (PREPOSICOES.has(tok)) {
          return '<span class="tok-prep">' + escaparHtml(tok) + "</span>";
        }
        if (PALAVRAS.has(tok)) {
          return '<span class="tok-palavra">' + escaparHtml(tok) + "</span>";
        }
        return escaparHtml(tok);
      })
      .join("");

    const htmlComent = parteComent
      ? '<span class="tok-comentario">' + escaparHtml(parteComent) + "</span>"
      : "";

    return htmlCodigo + htmlComent;
  }

  function realcarCodigo(codigo) {
    return codigo.split("\n").map(realcarLinha).join("\n");
  }

  const tabs = document.querySelectorAll(".tab-nivel");
  const elFicheiro = document.getElementById("nivel-ficheiro");
  const elCodigo = document.getElementById("nivel-codigo");
  const elTitulo = document.getElementById("nivel-titulo");
  const elDesc = document.getElementById("nivel-descricao");
  const elPontos = document.getElementById("nivel-pontos");
  const elRodape = document.getElementById("nivel-rodape");
  const btnCopiarCodigo = document.getElementById("btn-copiar-nivel");
  let codigoAtual = NIVEIS["1"].codigo;

  function selecionarNivel(chave) {
    const dados = NIVEIS[chave];
    if (!dados) return;

    tabs.forEach(function (t) {
      const ativo = t.getAttribute("data-nivel") === chave;
      t.classList.toggle("ativo", ativo);
      t.setAttribute("aria-selected", ativo ? "true" : "false");
    });

    codigoAtual = dados.codigo;
    if (elFicheiro) elFicheiro.textContent = dados.ficheiro;
    if (elCodigo) elCodigo.innerHTML = realcarCodigo(dados.codigo);
    if (elTitulo) elTitulo.textContent = dados.titulo;
    if (elDesc) elDesc.textContent = dados.descricao;
    if (elRodape) elRodape.textContent = dados.rodape;
    if (elPontos) {
      elPontos.innerHTML = dados.pontos
        .map(function (p) { return "<li>" + escaparHtml(p) + "</li>"; })
        .join("");
    }
  }

  tabs.forEach(function (btn) {
    btn.addEventListener("click", function () {
      selecionarNivel(btn.getAttribute("data-nivel"));
    });
  });

  if (btnCopiarCodigo) {
    btnCopiarCodigo.addEventListener("click", function () {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(codigoAtual).then(function () {
          btnCopiarCodigo.textContent = "Copiado!";
          setTimeout(function () { btnCopiarCodigo.textContent = "Copiar código"; }, 1600);
        });
      }
    });
  }

  document.querySelectorAll("[data-copiar-cmd]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      const cmd = btn.getAttribute("data-copiar-cmd") || "";
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(cmd).then(function () {
          btn.textContent = "Copiado!";
          setTimeout(function () { btn.textContent = "Copiar"; }, 1600);
        });
      }
    });
  });

  const menuBtn = document.getElementById("menu-btn");
  const navLinks = document.getElementById("nav-links");
  if (menuBtn && navLinks) {
    menuBtn.addEventListener("click", function () {
      const aberto = navLinks.classList.toggle("aberta");
      menuBtn.setAttribute("aria-expanded", aberto ? "true" : "false");
    });
    navLinks.querySelectorAll("a").forEach(function (link) {
      link.addEventListener("click", function () {
        navLinks.classList.remove("aberta");
        menuBtn.setAttribute("aria-expanded", "false");
      });
    });
  }

  const revelarEls = document.querySelectorAll(".revelar");
  if ("IntersectionObserver" in window) {
    const obs = new IntersectionObserver(
      function (entradas) {
        entradas.forEach(function (ent) {
          if (ent.isIntersecting) {
            ent.target.classList.add("visivel");
            obs.unobserve(ent.target);
          }
        });
      },
      { threshold: 0.08 }
    );
    revelarEls.forEach(function (el) { obs.observe(el); });
  } else {
    revelarEls.forEach(function (el) { el.classList.add("visivel"); });
  }

  selecionarNivel("1");
})();
