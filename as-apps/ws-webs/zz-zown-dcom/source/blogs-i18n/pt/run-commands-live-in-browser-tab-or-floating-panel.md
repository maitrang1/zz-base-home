---
title: Execute Comandos Ao Vivo, Na Aba Do Navegador Ou No Painel Flutuante
date: 2026-07-09
excerpt: Digite ou cole um comando, veja rodar ao vivo. Numa aba do navegador, ou num pequeno painel flutuante. A escolha é sua.
---

**Requer:** Windows, macOS ou Linux, e um app gratuito chamado Node.js. Só isso.

Digite um comando. Clique em executar. Veja o resultado rodar em tempo real. Sem procurar janela de terminal. Sem perder histórico ao fechar.

## O Método Antigo

Você abre um terminal. Executa um comando. Fecha a janela. Da próxima vez, digita tudo de novo.

Dez comandos, dez janelas. Você perde a noção de qual está fazendo o quê.

## Duas Formas De Executar

Escolha a que combina com o seu momento.

- **Aba do navegador.** Abra como um site. Execute vários comandos em abas separadas, lado a lado.
- **Painel flutuante.** Uma janela pequena, sempre em primeiro plano. Não atrapalha, mas fica por perto.

Ambos executam os mesmos comandos. Ambos salvam o mesmo histórico. Alterne entre eles quando quiser.

## O Que Você Ganha

- **Saída ao vivo.** Veja um comando rodar em tempo real, sem esperar ele terminar.
- **Várias abas.** Cada aba tem seu próprio terminal, sua própria pasta, seu próprio histórico.
- **Histórico salvo.** Todo comando executado é salvo. Clique em qualquer um anterior para rodar de novo.
- **Favoritos.** Marque um comando com estrela, dê um rótulo e uma cor. Encontre rápido na próxima vez.
- **Navegador de arquivos.** Escolha um script clicando, sem digitar o caminho completo.
- **Modo de observação.** Aponte para um arquivo ou pasta. Ele roda seu comando de novo assim que algo muda.
- **Busca.** Encontre qualquer palavra, em qualquer saída passada, em qualquer aba.

Nada sai do seu PC. Sem conta, sem nuvem, sem upload. Roda na sua máquina, para a sua máquina.

<div class="wrap-form">
<form class="cont-form" data-msg="command line runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CLI RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Digite seu e-mail. Enviamos o link de um arquivo zip. Dentro, uma pasta, `command-line-local-runner/`:
> - `00-start/` — lançador de clique duplo, um arquivo por sistema operacional
> - `cli-run/` — a ferramenta em si, versão navegador
>   - `css/` — estilos (`base.css`, `input.css`, `sidebar.css`, `output.css`, `modals.css`, `responsive.css`)
>   - `js/` — lógica (`state-globals.js`, `tabs-manager.js`, `run-command.js`, `output-display.js`, `history-sidebar.js`, `browse-files.js`, `ui-controls.js`, `init-startup.js`)
>   - `server.js`, `index.html` — os arquivos do app
> - `cli-run-mini/` — versão painel flutuante (`main.js`, `preload.js`, `package.json`)
> - `.10-documents/` — guia de instalação e passos de uso

Você não deveria precisar de dez janelas de terminal para rodar dez comandos. Uma aba, ou um painel pequeno, resolve.

Escolha sua visualização, rode seus comandos, e siga seu dia. Se isso te poupou de vasculhar histórico de terminal de novo, um brigadeiro faria meu dia.

Doar mantém essa ferramenta gratuita. Obrigado.
