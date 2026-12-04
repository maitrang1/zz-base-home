---
title: 实时运行命令，然后设置重复执行
date: 2026-09-21
excerpt: 在浏览器里实时运行命令。然后设置它自动重复，按你选的时间或触发条件。
---

**需要：** Windows。仅此而已。

输入一个命令，点击运行，实时看它执行。然后让它自己按你的设定重新运行。

## 输入命令，实时查看

像打开网页一样打开它。输入命令，点击运行，输出会一行一行实时显示。不用找终端窗口，也不用等命令跑完才能看到结果。

启动服务器也一样。它会持续运行，日志持续输出，点一下就能干净地停止，端口不会被占用。

## 再也不用重新输入

你运行过的每个命令都会保存下来，点一下就能再次运行。

把常用的命令加上星标，起个名字，配个颜色，方便快速找到。可以同时打开多个标签页，各自独立的文件夹和历史记录。可以搜索所有内容，任何词，任何过去的输出。

## 设置好，然后不用管

这是终端做不到的事。

选好一个命令，再选好它什么时候运行。每天早上9点。只运行一次，在你选的日期。电脑一开机就运行。文件一变化就运行。甚至插上充电器的那一刻就运行。

你不用一直盯着时钟。它会替你盯着，时间一到就自动执行命令。

随时点开一个任务，看它上次什么时候运行过，查看真实的输出记录。关掉某个任务不会删除它，随时可以再打开。

<div class="wrap-form">
<form class="cont-form" data-msg="local command runner">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE CMD RUNNER</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> 输入你的邮箱，我们发送压缩包链接。里面是一个文件夹，`command-line-local-runner-2/`：
> - `00-start/` — 双击启动，每个系统各一个文件
> - `bin-win/` — 程序本体（Windows），`cmd-run.exe`
> - `module/` — 调度器和命令引擎（源码）
> - `shared/` — 网页服务器（源码）
> - `ui-webs/` — 你在浏览器里看到的页面
>   - `css/` — 样式（`base.css`、`input.css`、`sidebar.css`、`output.css`、`modals.css`、`responsive.css`、`tasks.css`）
>   - `js/` — 逻辑（`state-globals.js`、`tabs-manager.js`、`run-command.js`、`output-display.js`、`history-sidebar.js`、`browse-files.js`、`ui-controls.js`、`tasks-panel.js`、`init-startup.js`）
> - `ui-mini/` — 浮动面板版本（可选）
> - `.10-documents/` — 使用说明和操作步骤

你不该需要死记要运行什么命令，也不该干坐着等合适的时机。输入一次，让它实时运行，或者让它自己运行。

这次为了把时间掐得准，花了不少真功夫。要是它就这样悄悄替你把每天的活干了，来一杯奶茶正好。

捐款能帮我做出下一个工具。谢谢你。
