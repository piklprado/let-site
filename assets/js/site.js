/* Comportamentos mínimos do site. Sem JavaScript, tudo continua acessível:
   o menu aparece aberto e as abas de Pessoas viram duas seções em sequência. */
(function () {
  // Menu em telas pequenas
  var botao = document.querySelector(".menu-botao");
  var nav = document.getElementById("menu-principal");
  if (botao && nav) {
    botao.addEventListener("click", function () {
      var aberto = nav.classList.toggle("aberta");
      botao.setAttribute("aria-expanded", aberto ? "true" : "false");
    });
  }

  // Lembra o idioma escolhido (usado pelo redirecionamento da raiz do site)
  document.querySelectorAll("[data-idioma]").forEach(function (a) {
    a.addEventListener("click", function () {
      try { localStorage.setItem("idioma", a.getAttribute("data-idioma")); } catch (e) {}
    });
  });
  try { localStorage.setItem("idioma", document.documentElement.lang); } catch (e) {}

  // Abas (Pessoas: equipe atual / ex-integrantes). O endereço #âncora
  // seleciona a aba, então links como pessoas/#ex-integrantes funcionam.
  document.querySelectorAll("[data-abas]").forEach(function (caixa) {
    var abas = Array.prototype.slice.call(caixa.querySelectorAll('[role="tab"]'));
    var paineis = abas.map(function (a) { return document.getElementById(a.getAttribute("aria-controls")); });

    function seleciona(i, foco) {
      abas.forEach(function (a, j) {
        var ativo = i === j;
        a.setAttribute("aria-selected", ativo ? "true" : "false");
        a.setAttribute("tabindex", ativo ? "0" : "-1");
        if (paineis[j]) paineis[j].hidden = !ativo;
      });
      if (foco) abas[i].focus();
    }
    function pelaAncora() {
      var id = decodeURIComponent(location.hash.slice(1));
      var i = abas.findIndex(function (a) { return a.getAttribute("aria-controls") === id; });
      seleciona(i < 0 ? 0 : i, false);
    }

    abas.forEach(function (a, i) {
      a.addEventListener("click", function (ev) {
        ev.preventDefault();
        seleciona(i, false);
        history.replaceState(null, "", "#" + a.getAttribute("aria-controls"));
      });
      a.addEventListener("keydown", function (ev) {
        var n = abas.length;
        if (ev.key === "ArrowRight") { ev.preventDefault(); abas[(i + 1) % n].click(); seleciona((i + 1) % n, true); }
        if (ev.key === "ArrowLeft") { ev.preventDefault(); abas[(i - 1 + n) % n].click(); seleciona((i - 1 + n) % n, true); }
      });
    });
    window.addEventListener("hashchange", pelaAncora);
    pelaAncora();
  });
  // Linhas de pesquisa: um link para um projeto (#id) abre o quadro da linha
  function abreAncora() {
    var id = decodeURIComponent(location.hash.slice(1));
    var alvo = id && document.getElementById(id);
    if (!alvo) return;
    var d = alvo.closest("details");
    if (d && !d.open) { d.open = true; alvo.scrollIntoView(); }
  }
  abreAncora();
  window.addEventListener("hashchange", abreAncora);
})();
