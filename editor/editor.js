(function () {
  "use strict";

  // Exemplos pré-carregados por nível pedagógico.
  const EXEMPLOS = {
    ola_mundo: `; O teu primeiro programa em LusoCódigo (Nível 3)

função principal devolve inteiro_64:
    escrever_linha("Olá, Mundo em LusoCódigo!")
    devolver 0
`,
    funcao_ciclo: `; Funções, listas e ciclo (Nível 3)

função somar_pares(lista numeros) devolve inteiro_64:
    inteiro_64 total = 0
    para_cada inteiro_64 n em numeros:
        se (n resto 2) igual 0:
            total = total + n
    devolver total

função principal devolve inteiro_64:
    lista valores = [2, 5, 8, 11, 14]
    inteiro_64 soma = somar_pares(valores)
    escrever("Soma dos números pares: ")
    escrever_linha(inteiro_para_texto(soma))
    devolver 0
`,
    tabuada: `; Tabuada do 7 com ciclo enquanto (Nível 3)

função principal devolve inteiro_64:
    inteiro_64 i = 1
    enquanto i menor_ou_igual 10:
        escrever("7 x ")
        escrever(inteiro_para_texto(i))
        escrever(" = ")
        escrever_linha(inteiro_para_texto(7 * i))
        i = i + 1
    devolver 0
`,
    janela_2d_som: `; Janela gráfica 2D e som no navegador (Nível 3)

função principal devolve inteiro_64:
    ponteiro jan = sistema_criar_janela("Teste 2D em LusoCódigo", 320, 192, 2)
    inteiro_64 px = 40
    inteiro_64 py = 80
    inteiro_64 vx = 3
    sistema_tocar_som(523, 90)
    enquanto sistema_janela_ativa(jan):
        se sistema_tecla_premida(37):
            px = px - 4
        se sistema_tecla_premida(39):
            px = px + 4
        se sistema_tecla_premida(32):
            sistema_tocar_som(659, 60)
        px = px + vx
        se px maior_que 280 ou px menor_que 10:
            vx = 0 - vx
        sistema_limpar_janela(jan, 0x0F172A)
        sistema_desenhar_retângulo(jan, 0, 156, 320, 36, 0x16A34A)
        sistema_desenhar_retângulo(jan, px, py, 28, 28, 0xE5B94E)
        sistema_mostrar_janela(jan)
        sistema_esperar_milissegundos(16)
    devolver 0
`,
    nivel2_fatorial: `; Fatorial recursivo (Nível 2 — Estruturado)

função fatorial(inteiro_64 n) devolve inteiro_64:
    se n menor_ou_igual 1:
        devolver 1
    se_não:
        devolver n * fatorial(n - 1)

função principal devolve inteiro_64:
    devolver fatorial(5)
`,
    nivel1_soma: `; Soma 1 + 2 + ... + 10 = 55 (Nível 1 — Portátil)
.nível 1

inicio:
    mover_valor 0 para acumulador
    mover_valor 10 para contador
ciclo:
    somar contador em acumulador
    decrementar contador
    comparar contador com 0
    saltar_se_diferente ciclo
    retornar
`,
    nivel04_soma: `; Montagem Luso (Nível 0.4 — x86_64)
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
    retornar
`
  };

  // Vocabulário base para realce sintático em tempo real.
  const PALAVRAS = new Set([
    "função", "devolve", "devolver", "se", "se_não", "se_não_se", "enquanto",
    "para_cada", "em", "de", "até", "quebrar", "continuar", "estrutura",
    "lista", "dicionário", "texto", "inteiro_64", "inteiro_32", "inteiro_16",
    "inteiro_8", "decimal", "booleano", "caractere", "ponteiro", "vazio",
    "importar", "como", "externo", "menor_ou_igual", "maior_ou_igual",
    "menor_que", "maior_que", "igual", "diferente", "resto", "e", "ou",
    "não", "e_bit", "ou_bit", "ou_exclusivo_bit", "inverter_bits",
    "deslocar_esquerda", "deslocar_direita", "verdadeiro", "falso",
    "montador_início", "montador_fim", "mover_valor", "somar", "subtrair",
    "decrementar", "incrementar", "comparar", "saltar_se_diferente", "retornar"
  ]);

  const FUNCOES_PADRAO = new Set([
    "escrever", "escrever_linha", "ler_linha", "inteiro_para_texto",
    "decimal_para_texto", "para_inteiro", "para_decimal", "comprimento",
    "comprimento_octetos", "adicionar", "remover_último", "somar_lista",
    "máximo", "mínimo", "valor_absoluto", "contém_chave", "textos_iguais",
    "concatenar", "caractere_em", "contagem_referências", "alocar_memória",
    "libertar_memória"
  ]);

  const PREPOSICOES = new Set([
    "para", "em", "de", "com", "por", "a", "sobre", "no", "na", "do", "da", "ao"
  ]);

  // Referências aos elementos da interface do editor e painéis de saída.
  const elEstado = document.getElementById("estado-motor");
  const elSaidaEstado = document.getElementById("saida-estado");
  const elExemplo = document.getElementById("select-exemplo");
  const elNome = document.getElementById("nome-ficheiro");
  const elTextarea = document.getElementById("editor-texto");
  const elRealce = document.getElementById("editor-realce");
  const elNumLinhas = document.getElementById("num-linhas");
  const elSobreposicao = document.querySelector(".editor-sobreposicao");
  const elPopup = document.getElementById("popup-sugestoes");
  const elDiags = document.getElementById("painel-diagnosticos");
  const elPreview = document.getElementById("preview-execucao");
  const elConsola = document.getElementById("consola-saida");
  const elConsolaInput = document.getElementById("consola-input");
  const elFormConsola = document.getElementById("form-consola");

  const btnNovo = document.getElementById("btn-novo");
  const btnExecutar = document.getElementById("btn-executar");
  const btnVerificar = document.getElementById("btn-verificar");
  const btnCorrigir = document.getElementById("btn-corrigir");
  const btnSugestoes = document.getElementById("btn-sugestoes");
  const btnRaiox = document.getElementById("btn-raiox");
  const selTraduzir = document.getElementById("select-traduzir");
  const btnGuardar = document.getElementById("btn-guardar");
  const selExportar = document.getElementById("select-exportar");
  const btnPartilhar = document.getElementById("btn-partilhar");
  const btnLimparSaida = document.getElementById("btn-limpar-saida");

  const abaExecucao = document.getElementById("aba-execucao");
  const abaConsola = document.getElementById("aba-consola");
  const abaGuia = document.getElementById("aba-guia");
  const painelExecucao = document.getElementById("painel-execucao");
  const painelConsola = document.getElementById("painel-consola");
  const painelGuia = document.getElementById("painel-guia");

  const modalPartilhar = document.getElementById("modal-partilhar");
  const inputPartNome = document.getElementById("partilhar-nome");
  const inputPartDesc = document.getElementById("partilhar-desc");
  const modalEstado = document.getElementById("modal-estado");
  const btnFecharModal = document.getElementById("btn-fechar-modal");
  const btnConfirmarPartilha = document.getElementById("btn-confirmar-partilha");
  const grelhaComunidade = document.getElementById("grelha-comunidade");

  let pyodide = null;
  let motorPronto = false;
  let diagTimer = null;
  let sugTimer = null;
  let versaoDoc = 1;
  let sugestoesAtuais = [];
  let idxSugestao = 0;

  // Realce de sintaxe, numeração de linhas e gestão das abas de saída.
  function escaparHtml(str) {
    return String(str).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
  }

  function definirSaidaEstado(texto, tipo) {
    if (!elSaidaEstado) return;
    elSaidaEstado.textContent = texto;
    elSaidaEstado.className = "saida-estado" + (tipo ? " " + tipo : "");
  }

  function realcarLinha(linha) {
    const idxComent = linha.indexOf(";");
    const parteCodigo = idxComent >= 0 ? linha.slice(0, idxComent) : linha;
    const parteComent = idxComent >= 0 ? linha.slice(idxComent) : "";

    const tokens = parteCodigo.split(/("[^"]*"|\.[A-Za-zÀ-ÿ0-9_]+|[A-Za-zÀ-ÿ_][A-Za-zÀ-ÿ0-9_]*|\b(?:0x[0-9a-fA-F]+|\d+(?:\.\d+)?)\b)/g);
    const htmlCodigo = tokens
      .map(function (tok) {
        if (!tok) return "";
        if (tok.startsWith('"') && tok.endsWith('"')) {
          return '<span class="tok-texto">' + escaparHtml(tok) + "</span>";
        }
        if (tok.startsWith(".")) {
          return '<span class="tok-diretiva">' + escaparHtml(tok) + "</span>";
        }
        if (/^(?:0x[0-9a-fA-F]+|\d+(?:\.\d+)?)$/.test(tok)) {
          return '<span class="tok-num">' + escaparHtml(tok) + "</span>";
        }
        if (tok.startsWith("sistema_")) {
          return '<span class="tok-sistema">' + escaparHtml(tok) + "</span>";
        }
        if (FUNCOES_PADRAO.has(tok)) {
          return '<span class="tok-funcao">' + escaparHtml(tok) + "</span>";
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

  function atualizarRealceELinhas() {
    const val = elTextarea.value;
    const linhas = val.split("\n");
    elRealce.innerHTML = linhas.map(realcarLinha).join("\n") + "\n";
    let nums = "";
    for (let i = 1; i <= linhas.length; i++) {
      nums += i + (i < linhas.length ? "\n" : "");
    }
    elNumLinhas.textContent = nums;
    sincronizarScroll();
  }

  function sincronizarScroll() {
    elRealce.scrollTop = elTextarea.scrollTop;
    elRealce.scrollLeft = elTextarea.scrollLeft;
    elNumLinhas.scrollTop = elTextarea.scrollTop;
  }

  function ativarAba(qual) {
    const abas = [
      { id: "execucao", btn: abaExecucao, painel: painelExecucao },
      { id: "consola", btn: abaConsola, painel: painelConsola },
      { id: "guia", btn: abaGuia, painel: painelGuia }
    ];
    abas.forEach(function (a) {
      const ativo = a.id === qual;
      a.btn.classList.toggle("ativa", ativo);
      a.btn.setAttribute("aria-selected", ativo ? "true" : "false");
      a.painel.classList.toggle("ativa", ativo);
    });
  }

  function escreverConsola(texto, limpar) {
    if (limpar) {
      elConsola.textContent = texto;
    } else {
      elConsola.textContent += (elConsola.textContent.endsWith("\n") || !elConsola.textContent ? "" : "\n") + texto;
    }
    elConsola.scrollTop = elConsola.scrollHeight;
  }

  function mostrarCartaoPreview(titulo, texto, corTitulo) {
    const cor = corTitulo || "#38bdf8";
    elPreview.srcdoc =
      '<!DOCTYPE html><html lang="pt"><body style="margin:0;padding:24px;background:#020617;color:#cbd5e1;font-family:system-ui,sans-serif;">' +
      '<h3 style="margin:0 0 10px;color:' + cor + ';">' + escaparHtml(titulo) + "</h3>" +
      '<pre style="margin:0;white-space:pre-wrap;font-family:ui-monospace,monospace;font-size:14px;line-height:1.55;color:#e2e8f0;">' +
      escaparHtml(texto) +
      "</pre></body></html>";
  }

  function definirBotoesAtivos(ativo) {
    [btnExecutar, btnVerificar, btnCorrigir, btnSugestoes, btnRaiox, selTraduzir, selExportar, btnPartilhar].forEach(function (el) {
      el.disabled = !ativo;
    });
  }

  // Inicialização do motor Python (Pyodide) e do servidor LSP no navegador.
  async function inicializarPyodide() {
    try {
      const pyodideScript = document.createElement("script");
      pyodideScript.src = "https://cdn.jsdelivr.net/pyodide/v0.27.5/full/pyodide.js";
      await new Promise(function (resolve, reject) {
        pyodideScript.onload = resolve;
        pyodideScript.onerror = function () { reject(new Error("Falha ao carregar Pyodide.")); };
        document.head.appendChild(pyodideScript);
      });

      pyodide = await window.loadPyodide({
        indexURL: "https://cdn.jsdelivr.net/pyodide/v0.27.5/full/"
      });

      const respZip = await fetch("./lusocodigo_runtime.zip");
      if (!respZip.ok) {
        throw new Error("Não foi possível descarregar lusocodigo_runtime.zip.");
      }
      const zipBuf = await respZip.arrayBuffer();
      pyodide.FS.writeFile("/tmp/lusocodigo_runtime.zip", new Uint8Array(zipBuf));

      await pyodide.runPythonAsync(`
import io, json, os, re, shlex, sys, zipfile
from pathlib import Path

pkg_dir = Path("/tmp/lusocodigo_pkg")
pkg_dir.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile("/tmp/lusocodigo_runtime.zip", "r") as zf:
    zf.extractall(pkg_dir)

if str(pkg_dir) not in sys.path:
    sys.path.insert(0, str(pkg_dir))

work_dir = Path("/tmp/work")
work_dir.mkdir(parents=True, exist_ok=True)
os.chdir(work_dir)

from lusocodigo.ferramentas.dicionario_ortografico import VocabularioLusoCodigo, detetar_nivel_codigo, remover_diacriticos
from lusocodigo.ferramentas.servidor_editor import ServidorLSP
from lusocodigo.ferramentas.linha_comandos import executar_cli as cli_main
from lusocodigo.nucleo.recursos import obter_versao_pacote

_VOCAB = VocabularioLusoCodigo()
_LSP = ServidorLSP(vocabulario=_VOCAB)
_DOC_URI = "file:///tmp/work/programa.luso"
_LSP.processar_mensagem({
    "jsonrpc": "2.0",
    "method": "textDocument/didOpen",
    "params": {"textDocument": {"uri": _DOC_URI, "languageId": "lusocodigo", "version": 1, "text": ""}},
})

_SNIPPETS_INICIANTE = [
    ("escrever_linha", "funcao_padrao", 'escrever_linha("$0")', "Imprime texto e muda de linha."),
    ("escrever", "funcao_padrao", 'escrever("$0")', "Imprime texto sem mudar de linha."),
    ("inteiro_para_texto", "funcao_padrao", "inteiro_para_texto($0)", "Converte um número inteiro para texto."),
    ("decimal_para_texto", "funcao_padrao", "decimal_para_texto($0)", "Converte um número decimal para texto."),
    ("para_inteiro", "funcao_padrao", "para_inteiro($0)", "Converte texto para inteiro_64."),
    ("para_decimal", "funcao_padrao", "para_decimal($0)", "Converte texto para decimal."),
    ("ler_linha", "funcao_padrao", "ler_linha()", "Lê uma linha de texto da entrada."),
    ("se ... se_não", "estrutura_controlo", 'se $0:\\n    escrever_linha("")\\nse_não:\\n    escrever_linha("")', "Condição com alternativa se_não."),
    ("enquanto", "estrutura_controlo", "enquanto $0:\\n    ", "Ciclo que repete enquanto a condição for verdadeira."),
    ("para_cada", "estrutura_controlo", "para_cada inteiro_64 item em $0:\\n    ", "Percorre cada elemento de uma lista."),
    ("função", "declaracao", "função $0 devolve inteiro_64:\\n    devolver 0", "Declara uma função com tipo de retorno."),
    ("estrutura", "declaracao", "estrutura $0:\\n    texto nome", "Define um tipo composto com campos."),
    ("lista", "tipo", "lista $0 = []", "Cria uma lista dinâmica."),
    ("sistema_criar_janela", "sistema_2d", 'sistema_criar_janela("$0", 320, 192, 2)', "Abre uma janela gráfica 2D (título, largura, altura, escala)."),
    ("sistema_janela_ativa", "sistema_2d", "sistema_janela_ativa($0)", "Verifica se a janela 2D continua aberta."),
    ("sistema_limpar_janela", "sistema_2d", "sistema_limpar_janela($0, 0x0F172A)", "Pinta toda a janela com uma cor hexadecimal."),
    ("sistema_desenhar_retângulo", "sistema_2d", "sistema_desenhar_retângulo($0, 10, 10, 40, 40, 0xE5B94E)", "Desenha um retângulo preenchido na janela."),
    ("sistema_mostrar_janela", "sistema_2d", "sistema_mostrar_janela($0)", "Atualiza o ecrã com o desenho atual."),
    ("sistema_tecla_premida", "sistema_2d", "sistema_tecla_premida($0)", "Verifica se uma tecla (ex.: 32=Espaço, 37/39=Setas) está premida."),
    ("sistema_esperar_milissegundos", "sistema_2d", "sistema_esperar_milissegundos($0)", "Pausa a execução em milissegundos (ex.: 16 para ~60 quadros por segundo)."),
    ("sistema_tocar_som", "sistema_audio", "sistema_tocar_som($0, 120)", "Toca um som (frequência em Hz, duração em ms)."),
]

_CAT_LABEL = {
    "palavra_chave": "palavra",
    "tipo": "tipo",
    "funcao_padrao": "função",
    "sistema_2d": "sistema 2D",
    "sistema_audio": "sistema som",
    "estrutura_controlo": "bloco",
    "declaracao": "modelo",
    "simbolo": "local",
    "diretiva_montagem": "diretiva",
    "instrucao": "instrução",
    "registo": "registo",
}

def _eh_contexto_montagem(codigo: str, linha: int) -> bool:
    linhas = codigo.splitlines()
    for ln in linhas[:8]:
        m = re.match(r"^\\s*\\.n[íi]vel\\s+(0\\.[1-4]|1)\\b", ln)
        if m:
            return True
    dentro_asm = False
    for idx, ln in enumerate(linhas[: linha + 1]):
        s = ln.strip().lower()
        if s.startswith("montador_início") or s.startswith("montador_inicio"):
            dentro_asm = True
        elif s.startswith("montador_fim"):
            dentro_asm = False
    return dentro_asm

def _web_sincronizar_codigo(codigo: str, versao: int) -> str:
    Path("/tmp/work/programa.luso").write_text(codigo, encoding="utf-8")
    msgs = _LSP.processar_mensagem({
        "jsonrpc": "2.0",
        "method": "textDocument/didChange",
        "params": {
            "textDocument": {"uri": _DOC_URI, "version": versao},
            "contentChanges": [{"text": codigo}],
        },
    })
    diags = []
    for m in msgs:
        if m.get("method") == "textDocument/publishDiagnostics":
            diags = m.get("params", {}).get("diagnostics", [])
    return json.dumps(diags, ensure_ascii=False)

def _web_completar(codigo: str, linha: int, coluna: int) -> str:
    linhas = codigo.splitlines()
    conteudo_linha = linhas[linha] if 0 <= linha < len(linhas) else ""
    pref = ""
    i = min(coluna, len(conteudo_linha))
    while i > 0 and (conteudo_linha[i - 1].isalnum() or conteudo_linha[i - 1] in "_."):
        i -= 1
    pref = conteudo_linha[i:min(coluna, len(conteudo_linha))]
    pref_norm = remover_diacriticos(pref).casefold()
    em_montagem = _eh_contexto_montagem(codigo, linha)

    candidatos = []
    vistos = set()

    def _adicionar(label: str, cat: str, snippet: str, detail: str, peso_base: int) -> None:
        if label in vistos:
            return
        label_norm = remover_diacriticos(label).casefold()
        if not pref_norm:
            score = peso_base
        elif label_norm.startswith(pref_norm):
            score = peso_base
        elif pref_norm in label_norm:
            score = peso_base + 50
        else:
            return
        vistos.add(label)
        candidatos.append((
            score,
            len(label),
            {
                "label": label,
                "categoria": _CAT_LABEL.get(cat, cat),
                "snippet": snippet,
                "detail": detail,
            },
        ))

    if not em_montagem:
        for label, cat, snip, desc in _SNIPPETS_INICIANTE:
            _adicionar(label, cat, snip, desc, 0)

    _LSP.documentos[_DOC_URI] = codigo
    msgs = _LSP.processar_mensagem({
        "jsonrpc": "2.0",
        "id": 99,
        "method": "textDocument/completion",
        "params": {
            "textDocument": {"uri": _DOC_URI},
            "position": {"line": linha, "character": coluna},
        },
    })
    if msgs and isinstance(msgs[0].get("result"), list):
        for it in msgs[0]["result"]:
            lbl = str(it.get("label", ""))
            det = str(it.get("detail", ""))
            if not em_montagem and ("[instrucao]" in det or "[registo]" in det):
                continue
            cat = "simbolo" if "[simbolo_documento]" in det else "palavra_chave"
            desc = det.split("]", 1)[1].strip() if "]" in det else det
            _adicionar(lbl, cat, lbl, desc, 10)

    for entrada in _VOCAB.entradas.values():
        if not em_montagem and entrada.categoria in {"instrucao", "registo", "diretiva_montagem"}:
            continue
        if em_montagem and entrada.categoria in {"palavra_chave", "tipo", "funcao_padrao"}:
            continue
        cat = "sistema_2d" if entrada.termo.startswith("sistema_") else entrada.categoria
        peso = 15 if entrada.termo.startswith("sistema_") else 20
        _adicionar(entrada.termo, cat, entrada.termo, entrada.descricao, peso)

    candidatos.sort(key=lambda x: (x[0], x[1], x[2]["label"]))
    return json.dumps([c[2] for c in candidatos[:14]], ensure_ascii=False)

def _web_corrigir(codigo: str) -> str:
    return _VOCAB.corrigir_texto_completo(codigo)

def _web_executar_cli(codigo: str, args_list: list[str]) -> str:
    Path("/tmp/work/programa.luso").write_text(codigo, encoding="utf-8")
    buf_out = io.StringIO()
    buf_err = io.StringIO()
    old_out, old_err = sys.stdout, sys.stderr
    sys.stdout, sys.stderr = buf_out, buf_err
    rc = 0
    try:
        rc = int(cli_main(args_list))
    except SystemExit as exc:
        rc = int(exc.code) if isinstance(exc.code, int) else 1
    except Exception as exc:
        buf_err.write(str(exc))
        rc = 1
    finally:
        sys.stdout, sys.stderr = old_out, old_err
    return json.dumps({
        "rc": rc,
        "stdout": buf_out.getvalue(),
        "stderr": buf_err.getvalue(),
    }, ensure_ascii=False)

def _web_executar_linha(codigo: str, linha_cmd: str) -> str:
    partes = shlex.split(linha_cmd.strip())
    if not partes:
        return json.dumps({"rc": 0, "stdout": "", "stderr": ""})
    if partes[0] == "lusocodigo":
        partes = partes[1:]
    return _web_executar_cli(codigo, partes)

def _web_compilar_execucao(codigo: str) -> str:
    nivel = detetar_nivel_codigo(codigo)
    saida_html = Path("/tmp/work/saida.html")
    if saida_html.exists():
        saida_html.unlink()
    if nivel in (2, 3):
        res_json = _web_executar_cli(codigo, ["compilar", "programa.luso", "formato", "executavel_web", "saida", "saida.html"])
        res = json.loads(res_json)
        if res["rc"] == 0 and saida_html.is_file():
            res["modo"] = "html"
            res["html"] = saida_html.read_text(encoding="utf-8")
        else:
            res["modo"] = "erro"
        return json.dumps(res, ensure_ascii=False)
    res_json = _web_executar_cli(codigo, ["simular", "programa.luso", "com", "rastreio"])
    res = json.loads(res_json)
    res["modo"] = "simular" if res["rc"] == 0 else "erro"
    res["nivel"] = nivel
    return json.dumps(res, ensure_ascii=False)

def _web_exportar_formato(codigo: str, formato: str, nome_saida: str) -> dict[str, object]:
    p_saida = Path(nome_saida)
    if p_saida.exists():
        p_saida.unlink()
    res_json = _web_executar_cli(codigo, ["compilar", "programa.luso", "formato", formato, "saida", nome_saida])
    res = json.loads(res_json)
    if res["rc"] == 0 and p_saida.is_file():
        return {"ok": True, "bytes": p_saida.read_bytes(), "msg": res["stdout"]}
    return {"ok": False, "bytes": b"", "msg": res["stderr"] or res["stdout"]}

_VERSAO_LUSO = obter_versao_pacote()
`);

      const versao = pyodide.globals.get("_VERSAO_LUSO");
      motorPronto = true;
      definirBotoesAtivos(true);
      elEstado.textContent = "Compilador LusoCódigo v" + versao + " e servidor de editor ativos";
      elEstado.classList.add("pronto");
      definirSaidaEstado("Compilador pronto", "ok");
      await atualizarDiagnosticos();
    } catch (err) {
      elEstado.textContent = "Erro ao carregar compilador: " + (err && err.message ? err.message : String(err));
      elEstado.classList.add("erro");
      definirSaidaEstado("Erro no motor", "erro");
    }
  }

  // Compilação, execução em WebAssembly e consola interativa LusoCódigo.
  async function atualizarDiagnosticos() {
    if (!motorPronto) return;
    versaoDoc += 1;
    pyodide.globals.set("_arg_codigo", elTextarea.value);
    pyodide.globals.set("_arg_versao", versaoDoc);
    const raw = await pyodide.runPythonAsync("_web_sincronizar_codigo(_arg_codigo, _arg_versao)");
    const diags = JSON.parse(raw);
    if (!diags.length) {
      elDiags.innerHTML = '<span class="diag-ok">Sem erros ou avisos ortográficos.</span>';
      return;
    }
    elDiags.innerHTML = diags
      .map(function (d) {
        const linha = (d.range && d.range.start ? d.range.start.line + 1 : 1);
        const col = (d.range && d.range.start ? d.range.start.character + 1 : 1);
        const ehErro = d.severity === 1;
        const msg = d.message || "Diagnóstico";
        const temSug = msg.match(/'([^']+)'/);
        const btnFix =
          d.code && String(d.code).includes("acentuacao") && temSug
            ? '<button type="button" class="btn-correcao" data-corrigir-tudo="1">Corrigir tudo</button>'
            : "";
        return (
          '<div class="diag-item' + (ehErro ? " erro" : "") + '">' +
          "<span>[Linha " + linha + ", Coluna " + col + "] " + escaparHtml(msg) + "</span>" +
          btnFix +
          "</div>"
        );
      })
      .join("");
  }

  async function executarPrograma() {
    if (!motorPronto) return;
    definirSaidaEstado("A compilar...", "aviso");
    pyodide.globals.set("_arg_codigo", elTextarea.value);
    const raw = await pyodide.runPythonAsync("_web_compilar_execucao(_arg_codigo)");
    const res = JSON.parse(raw);
    if (res.modo === "html" && res.html) {
      ativarAba("execucao");
      elPreview.srcdoc = res.html;
      definirSaidaEstado("✓ Executado (WebAssembly)", "ok");
      escreverConsola("[executar] Compilado para WebAssembly com sucesso.\n", false);
    } else if (res.modo === "simular") {
      ativarAba("execucao");
      const saidaSim = (res.stdout || "").trim();
      mostrarCartaoPreview("Simulação concluída (Baixo Nível)", saidaSim || "Programa executado sem saída.", "#22c55e");
      escreverConsola("$ lusocodigo simular programa.luso com rastreio\n" + saidaSim + "\n", true);
      definirSaidaEstado("✓ Simulado", "ok");
    } else {
      const errMsg = (res.stderr || res.stdout || "Erro ao compilar.").trim();
      ativarAba("execucao");
      mostrarCartaoPreview("Erro ao compilar", errMsg, "#f87171");
      escreverConsola("$ lusocodigo compilar ...\n" + errMsg + "\n", false);
      definirSaidaEstado("✗ Erro ao compilar", "erro");
    }
  }

  async function correrComandoConsola(cmdTexto, limparAntes) {
    if (!motorPronto) return;
    ativarAba("consola");
    if (limparAntes) {
      elConsola.textContent = "";
    }
    escreverConsola("$ lusocodigo " + cmdTexto.replace(/^lusocodigo\s+/, ""), false);
    pyodide.globals.set("_arg_codigo", elTextarea.value);
    pyodide.globals.set("_arg_cmd", cmdTexto);
    const raw = await pyodide.runPythonAsync("_web_executar_linha(_arg_codigo, _arg_cmd)");
    const res = JSON.parse(raw);
    if (res.stdout) escreverConsola(res.stdout, false);
    if (res.stderr) escreverConsola(res.stderr, false);
    if (res.rc === 0) {
      definirSaidaEstado("✓ Concluído", "ok");
    } else {
      definirSaidaEstado("✗ Com erro", "erro");
    }
    return res;
  }

  // Sugestões contextuais e inserção de blocos de código com recuo automático.
  function fecharSugestoes() {
    elPopup.classList.remove("visivel");
  }

  async function abrirSugestoes(automatico) {
    if (!motorPronto) return;
    const pos = elTextarea.selectionStart;
    const antes = elTextarea.value.slice(0, pos);
    const mPref = antes.match(/[A-Za-zÀ-ÿ0-9_.]+$/);
    const pref = mPref ? mPref[0] : "";
    if (automatico && pref.length < 2 && !pref.startsWith(".") && !pref.startsWith("sistema_")) {
      fecharSugestoes();
      return;
    }

    const linhas = antes.split("\n");
    const linhaIdx = linhas.length - 1;
    const colIdx = linhas[linhaIdx].length;
    pyodide.globals.set("_arg_codigo", elTextarea.value);
    pyodide.globals.set("_arg_lin", linhaIdx);
    pyodide.globals.set("_arg_col", colIdx);
    const raw = await pyodide.runPythonAsync("_web_completar(_arg_codigo, _arg_lin, _arg_col)");
    sugestoesAtuais = JSON.parse(raw);
    idxSugestao = 0;
    if (!sugestoesAtuais.length) {
      fecharSugestoes();
      return;
    }
    elPopup.innerHTML = sugestoesAtuais
      .map(function (it, i) {
        return (
          '<div class="sugestao-item' + (i === 0 ? " ativa" : "") + '" data-idx="' + i + '">' +
          '<div class="sugestao-topo">' +
          '<span class="sugestao-nome">' + escaparHtml(it.label) + "</span>" +
          '<span class="sugestao-cat">' + escaparHtml(it.categoria || "") + "</span>" +
          "</div>" +
          '<span class="sugestao-detalhe">' + escaparHtml(it.detail || "") + "</span>" +
          "</div>"
        );
      })
      .join("");

    const maxW = elSobreposicao ? elSobreposicao.clientWidth : 400;
    const maxH = elSobreposicao ? elSobreposicao.clientHeight : 320;
    const leftPx = Math.max(8, Math.min(colIdx * 8.4 + 16 - elTextarea.scrollLeft, maxW - 320));
    const topPx = Math.max(8, Math.min((linhaIdx + 1) * 22 + 16 - elTextarea.scrollTop, maxH - 180));
    elPopup.style.left = leftPx + "px";
    elPopup.style.top = topPx + "px";
    elPopup.classList.add("visivel");
  }

  function inserirTextoComCursor(textoBruto, substituirPrefixo) {
    const pos = elTextarea.selectionStart;
    const fimSel = elTextarea.selectionEnd;
    const val = elTextarea.value;
    const antes = val.slice(0, pos);

    let ini = pos;
    if (substituirPrefixo) {
      const m = antes.match(/[A-Za-zÀ-ÿ0-9_.]+$/);
      if (m) ini = pos - m[0].length;
    }

    const iniLinha = val.lastIndexOf("\n", ini - 1) + 1;
    const indentMatch = val.slice(iniLinha, ini).match(/^\s*/);
    const indent = indentMatch ? indentMatch[0] : "";
    const comIndent = textoBruto.replace(/\n/g, "\n" + indent);

    const marcador = "$0";
    const idxCursor = comIndent.indexOf(marcador);
    const textoFinal = idxCursor >= 0 ? comIndent.replace(marcador, "") : comIndent;
    const novaPos = ini + (idxCursor >= 0 ? idxCursor : textoFinal.length);

    elTextarea.value = val.slice(0, ini) + textoFinal + val.slice(fimSel);
    elTextarea.selectionStart = elTextarea.selectionEnd = novaPos;
    fecharSugestoes();
    atualizarRealceELinhas();
    atualizarDiagnosticos();
    elTextarea.focus();
  }

  function aplicarSugestao(idx) {
    const item = sugestoesAtuais[idx];
    if (!item) return;
    inserirTextoComCursor(item.snippet || item.label, true);
  }

  function descarregarFicheiro(nome, conteudo, tipoMime) {
    const blob = new Blob([conteudo], { type: tipoMime });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = nome;
    document.body.appendChild(a);
    a.click();
    a.remove();
    setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
  }

  // Gestão de eventos de teclado, botões de barra e seleção de exemplos.
  elTextarea.addEventListener("input", function () {
    atualizarRealceELinhas();
    clearTimeout(diagTimer);
    diagTimer = setTimeout(atualizarDiagnosticos, 350);
    clearTimeout(sugTimer);
    sugTimer = setTimeout(function () { abrirSugestoes(true); }, 110);
  });
  elTextarea.addEventListener("scroll", sincronizarScroll);

  document.addEventListener("click", function (ev) {
    if (!ev.target.closest(".editor-sobreposicao") && !ev.target.closest("#btn-sugestoes")) {
      fecharSugestoes();
    }
  });

  elTextarea.addEventListener("keydown", function (ev) {
    if (elPopup.classList.contains("visivel")) {
      if (ev.key === "ArrowDown") {
        ev.preventDefault();
        idxSugestao = (idxSugestao + 1) % sugestoesAtuais.length;
        elPopup.querySelectorAll(".sugestao-item").forEach(function (el, i) {
          el.classList.toggle("ativa", i === idxSugestao);
        });
        return;
      }
      if (ev.key === "ArrowUp") {
        ev.preventDefault();
        idxSugestao = (idxSugestao - 1 + sugestoesAtuais.length) % sugestoesAtuais.length;
        elPopup.querySelectorAll(".sugestao-item").forEach(function (el, i) {
          el.classList.toggle("ativa", i === idxSugestao);
        });
        return;
      }
      if (ev.key === "Enter" || ev.key === "Tab") {
        ev.preventDefault();
        aplicarSugestao(idxSugestao);
        return;
      }
      if (ev.key === "Escape") {
        ev.preventDefault();
        fecharSugestoes();
        return;
      }
    }

    if (ev.ctrlKey && ev.code === "Space") {
      ev.preventDefault();
      abrirSugestoes(false);
      return;
    }
    if (ev.ctrlKey && ev.key === "Enter") {
      ev.preventDefault();
      executarPrograma();
      return;
    }
    if (ev.key === "Enter") {
      ev.preventDefault();
      const pos = elTextarea.selectionStart;
      const val = elTextarea.value;
      const iniLinha = val.lastIndexOf("\n", pos - 1) + 1;
      const linhaAtual = val.slice(iniLinha, pos);
      const indentMatch = linhaAtual.match(/^\s*/);
      let indent = indentMatch ? indentMatch[0] : "";
      if (linhaAtual.trimEnd().endsWith(":")) {
        indent += "    ";
      }
      elTextarea.value = val.slice(0, pos) + "\n" + indent + val.slice(elTextarea.selectionEnd);
      elTextarea.selectionStart = elTextarea.selectionEnd = pos + 1 + indent.length;
      atualizarRealceELinhas();
      return;
    }
    if (ev.key === "Tab") {
      ev.preventDefault();
      const s = elTextarea.selectionStart;
      const e = elTextarea.selectionEnd;
      if (ev.shiftKey) {
        const iniLinha = elTextarea.value.lastIndexOf("\n", s - 1) + 1;
        const prefixoLinha = elTextarea.value.slice(iniLinha, iniLinha + 4);
        const rem = prefixoLinha.match(/^ {1,4}/);
        if (rem) {
          const n = rem[0].length;
          elTextarea.value = elTextarea.value.slice(0, iniLinha) + elTextarea.value.slice(iniLinha + n);
          elTextarea.selectionStart = elTextarea.selectionEnd = Math.max(iniLinha, s - n);
          atualizarRealceELinhas();
        }
      } else {
        elTextarea.value = elTextarea.value.slice(0, s) + "    " + elTextarea.value.slice(e);
        elTextarea.selectionStart = elTextarea.selectionEnd = s + 4;
        atualizarRealceELinhas();
      }
    }
  });

  elPopup.addEventListener("mousedown", function (ev) {
    const item = ev.target.closest(".sugestao-item");
    if (item) {
      ev.preventDefault();
      aplicarSugestao(Number(item.getAttribute("data-idx")));
    }
  });

  elDiags.addEventListener("click", async function (ev) {
    if (ev.target.closest("[data-corrigir-tudo]") && motorPronto) {
      pyodide.globals.set("_arg_codigo", elTextarea.value);
      elTextarea.value = await pyodide.runPythonAsync("_web_corrigir(_arg_codigo)");
      atualizarRealceELinhas();
      await atualizarDiagnosticos();
      definirSaidaEstado("✓ Acentuação corrigida", "ok");
    }
  });

  document.querySelectorAll("[data-inserir-bloco]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      const bloco = btn.getAttribute("data-inserir-bloco") || "";
      inserirTextoComCursor(bloco, false);
    });
  });

  elExemplo.addEventListener("change", function () {
    const chave = elExemplo.value;
    if (EXEMPLOS[chave]) {
      elTextarea.value = EXEMPLOS[chave];
      elNome.value = chave + ".luso";
      fecharSugestoes();
      atualizarRealceELinhas();
      atualizarDiagnosticos();
      mostrarCartaoPreview("Exemplo carregado", "Clica em ▶ Executar para correr " + elNome.value + ".", "#38bdf8");
      definirSaidaEstado("Pronto", "");
    }
  });

  btnNovo.addEventListener("click", function () {
    elTextarea.value = `; Novo programa em LusoCódigo (Nível 3)\n\nfunção principal devolve inteiro_64:\n    escrever_linha("Olá!")\n    devolver 0\n`;
    elNome.value = "meu_programa.luso";
    fecharSugestoes();
    atualizarRealceELinhas();
    atualizarDiagnosticos();
    mostrarCartaoPreview("Novo ficheiro", "Escreve o teu código e clica em ▶ Executar.", "#38bdf8");
    definirSaidaEstado("Pronto", "");
    elTextarea.focus();
  });

  btnExecutar.addEventListener("click", executarPrograma);
  btnVerificar.addEventListener("click", async function () {
    await atualizarDiagnosticos();
    await correrComandoConsola("verificar programa.luso", true);
  });
  btnRaiox.addEventListener("click", function () {
    correrComandoConsola("inspecionar programa.luso com visual", true);
  });
  btnSugestoes.addEventListener("click", function () {
    elTextarea.focus();
    abrirSugestoes(false);
  });
  btnCorrigir.addEventListener("click", async function () {
    if (!motorPronto) return;
    const antes = elTextarea.value;
    pyodide.globals.set("_arg_codigo", antes);
    const depois = await pyodide.runPythonAsync("_web_corrigir(_arg_codigo)");
    elTextarea.value = depois;
    atualizarRealceELinhas();
    await atualizarDiagnosticos();
    definirSaidaEstado(depois !== antes ? "✓ Código corrigido" : "✓ Já está correto", "ok");
  });

  selTraduzir.addEventListener("change", function () {
    const nivel = selTraduzir.value;
    selTraduzir.value = "";
    if (!nivel) return;
    const extras = (nivel === "0.4" || nivel === "1") ? " com preposicoes" : "";
    correrComandoConsola("traduzir programa.luso para nivel " + nivel + extras, true);
  });

  btnGuardar.addEventListener("click", function () {
    let nome = (elNome.value || "meu_programa.luso").trim();
    if (!nome.endsWith(".luso")) nome += ".luso";
    descarregarFicheiro(nome, elTextarea.value, "text/plain;charset=utf-8");
    definirSaidaEstado("✓ Guardado: " + nome, "ok");
  });

  // Exportação para formatos nativos/Web, partilha no GitHub e galeria comunitária.
  selExportar.addEventListener("change", async function () {
    const formato = selExportar.value;
    selExportar.value = "";
    if (!formato || !motorPronto) return;
    const base = (elNome.value || "meu_programa").replace(/\.luso$/i, "");
    const ext = formato === "executavel_web" ? ".html" : formato === "executavel_windows" ? ".exe" : formato === "executavel_android" ? ".apk" : "";
    const saida = "/tmp/work/" + base + ext;
    definirSaidaEstado("A exportar...", "aviso");
    pyodide.globals.set("_arg_codigo", elTextarea.value);
    pyodide.globals.set("_arg_fmt", formato);
    pyodide.globals.set("_arg_saida", saida);
    const resProxy = await pyodide.runPythonAsync("_web_exportar_formato(_arg_codigo, _arg_fmt, _arg_saida)");
    const res = resProxy.toJs({ dict_converter: Object.fromEntries });
    resProxy.destroy();
    if (res.ok) {
      const dados = res.bytes instanceof Uint8Array ? res.bytes : new Uint8Array(res.bytes);
      descarregarFicheiro(base + ext, dados, "application/octet-stream");
      definirSaidaEstado("✓ Exportado: " + base + ext, "ok");
    } else {
      ativarAba("consola");
      escreverConsola("Erro ao exportar: " + res.msg + "\n", true);
      definirSaidaEstado("✗ Erro ao exportar", "erro");
    }
  });

  btnPartilhar.addEventListener("click", function () {
    const base = (elNome.value || "meu_programa").replace(/\.luso$/i, "");
    inputPartNome.value = base;
    modalEstado.textContent = "";
    modalPartilhar.classList.add("visivel");
  });
  btnFecharModal.addEventListener("click", function () {
    modalPartilhar.classList.remove("visivel");
  });

  btnConfirmarPartilha.addEventListener("click", async function () {
    if (!motorPronto) return;
    const nome = (inputPartNome.value || "meu_programa").trim();
    const desc = (inputPartDesc.value || "Programa em LusoCódigo").trim();
    modalEstado.textContent = "A verificar o código antes de enviar...";
    pyodide.globals.set("_arg_codigo", elTextarea.value);
    const raw = await pyodide.runPythonAsync('_web_executar_cli(_arg_codigo, ["verificar", "programa.luso"])');
    const res = JSON.parse(raw);
    if (res.rc !== 0) {
      modalEstado.textContent = "Corrige os erros antes de partilhar:\n" + (res.stderr || res.stdout);
      return;
    }
    const params = new URLSearchParams({
      template: "submeter_programa.yml",
      title: "[Programa] " + nome,
      nome: nome,
      descricao: desc,
      codigo: elTextarea.value
    });
    const url = "https://github.com/lusocodigo/o-meu-primeiro-programa/issues/new?" + params.toString();
    window.open(url, "_blank", "noopener");
    modalPartilhar.classList.remove("visivel");
  });

  abaExecucao.addEventListener("click", function () { ativarAba("execucao"); });
  abaConsola.addEventListener("click", function () { ativarAba("consola"); });
  abaGuia.addEventListener("click", function () { ativarAba("guia"); });

  btnLimparSaida.addEventListener("click", function () {
    if (painelConsola.classList.contains("ativa")) {
      elConsola.textContent = "";
    } else {
      ativarAba("execucao");
      mostrarCartaoPreview("Saída limpa", "Clica em ▶ Executar para correr o programa.", "#38bdf8");
    }
    definirSaidaEstado("Pronto", "");
  });

  document.querySelectorAll("[data-cmd]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      correrComandoConsola(btn.getAttribute("data-cmd"), false);
    });
  });

  elFormConsola.addEventListener("submit", function (ev) {
    ev.preventDefault();
    const cmd = elConsolaInput.value.trim();
    if (!cmd) return;
    elConsolaInput.value = "";
    correrComandoConsola(cmd, false);
  });

  async function carregarGaleriaComunidade() {
    try {
      const urlCat = "https://raw.githubusercontent.com/lusocodigo/o-meu-primeiro-programa/main/catalogo.json?t=" + Date.now();
      const resp = await fetch(urlCat, { cache: "no-store" });
      if (!resp.ok) throw new Error("Catálogo indisponível");
      const itens = await resp.json();
      if (!Array.isArray(itens) || !itens.length) {
        grelhaComunidade.innerHTML = '<article class="cartao"><h3>Sem programas ainda</h3><p>Sê o primeiro a partilhar um programa clicando em Partilhar no GitHub.</p></article>';
        return;
      }
      grelhaComunidade.innerHTML = itens
        .map(function (it) {
          const cam = String(it.caminho || "");
          const slug = cam.replace(/^programas\//, "");
          return (
            '<article class="cartao">' +
            "<h3>" + escaparHtml(it.nome + ".luso") + "</h3>" +
            "<p>" + escaparHtml(it.descricao || "") + "</p>" +
            '<p style="font-size:0.82rem;color:var(--texto-suave);">Autor: <code>@' + escaparHtml(it.autor || "") + "</code></p>" +
            '<div class="acoes" style="justify-content:flex-start;margin-top:12px;">' +
            '<button type="button" class="btn btn-primario" data-abrir-comunidade="' + escaparHtml(slug) + '">Abrir no Editor</button>' +
            '<a class="btn btn-secundario" href="https://github.com/lusocodigo/o-meu-primeiro-programa/blob/main/' + escaparHtml(cam) + '" target="_blank" rel="noopener">Ver no GitHub</a>' +
            "</div></article>"
          );
        })
        .join("");
    } catch (_) {
      grelhaComunidade.innerHTML =
        '<article class="cartao"><h3>Repositório Comunitário</h3><p>Os programas partilhados ficam guardados em <code>lusocodigo/o-meu-primeiro-programa</code>.</p><div class="acoes" style="justify-content:flex-start;margin-top:12px;"><a class="btn btn-secundario" href="https://github.com/lusocodigo/o-meu-primeiro-programa" target="_blank" rel="noopener">Abrir Repositório</a></div></article>';
    }
  }

  async function abrirProgramaComunidade(slug) {
    const limpo = String(slug || "").replace(/^programas\//, "").replace(/^\/+/, "");
    if (!limpo) return;
    try {
      const resp = await fetch("https://raw.githubusercontent.com/lusocodigo/o-meu-primeiro-programa/main/programas/" + limpo, { cache: "no-store" });
      if (!resp.ok) return;
      const codigo = await resp.text();
      elTextarea.value = codigo;
      elNome.value = limpo.split("/").pop() || "programa.luso";
      atualizarRealceELinhas();
      await atualizarDiagnosticos();
      window.scrollTo({ top: 0, behavior: "smooth" });
    } catch (_) {}
  }

  grelhaComunidade.addEventListener("click", function (ev) {
    const btn = ev.target.closest("[data-abrir-comunidade]");
    if (btn) abrirProgramaComunidade(btn.getAttribute("data-abrir-comunidade"));
  });

  elTextarea.value = EXEMPLOS.ola_mundo;
  atualizarRealceELinhas();
  mostrarCartaoPreview("Pronto", "Clica em ▶ Executar para correr o programa no navegador.", "#38bdf8");

  const qs = new URLSearchParams(window.location.search);
  const comParam = qs.get("comunidade");
  if (comParam) {
    abrirProgramaComunidade(comParam);
  }

  carregarGaleriaComunidade();
  inicializarPyodide();
})();
