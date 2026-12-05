::  plot-web-js: the workbench's browser glue
::
::    Only what needs the browser: Plotly.react and resize, the Run,
::    Cancel and auto-run timer, posting requests, re-posting the
::    named-chart long-polls, and loading the geo assets once a reply
::    says its figure needs them. Every reply comes from %plot-web ready to
::    apply: a themed figure, the editor's diagnostic, the status text,
::    the listing's HTML, or `stale` for one to ignore.
::
|%
++  app-js
  ^-  @t
  '''
  (() => {
    const byId = (id) => document.getElementById(id);
    const preview = byId('plot-preview');
    const problem = byId('plot-error');
    const runButton = byId('plot-run');
    const cancelButton = byId('plot-cancel');
    const runStatus = byId('run-status');
    const previewStatus = byId('preview-status');
    const autoRun = byId('plot-auto-run');
    const limit = byId('plot-cpu');
    const remoteTiles = byId('plot-remote-tiles');
    const remoteSymbols = byId('plot-remote-symbols');
    const settingsState = byId('plot-settings-state');
    const namedTree = byId('named-tree');
    const config = window.urui.config;
    //  the geo assets set window.Plotly while they load; keep our own
    const plotly = window.Plotly;
    let geoAssets = null;
    const loadGeo = () => geoAssets ??= new Promise((resolve) => {
      const script = document.createElement('script');
      script.src = `${config.appId.base}/plotly/geo-assets.js`;
      script.onload = () => {
        window.PlotlyGeoAssets = window.Plotly;
        window.Plotly = plotly;
        resolve();
      };
      script.onerror = () => {
        window.Plotly = plotly;
        geoAssets = null;
        resolve();
      };
      document.head.append(script);
    });
    let timer;
    let watching = null;

    const post = (route, body) => fetch(`${config.appId.base}/${route}`, {
      method: 'POST',
      credentials: 'include',
      headers: {'content-type': 'application/json'},
      body: JSON.stringify(body)
    }).then((response) => response.json()).catch(() => ({
      status: 'error',
      message: 'Plot did not answer',
      diagnostic: null
    }));
    const theme = () =>
      document.documentElement.dataset.effectiveTheme === 'dark'
        ? 'dark' : 'light';
    //  plotly removes a WebGL scene's canvas but leaves its context
    //  live, and the browser allows only a few; release each one
    //  whose canvas left the preview
    const release = (canvases) => {
      for (const canvas of canvases) {
        if (canvas.isConnected) continue;
        const gl = canvas.getContext('webgl2') ?? canvas.getContext('webgl')
          ?? canvas.getContext('experimental-webgl');
        gl?.getExtension('WEBGL_lose_context')?.loseContext();
      }
    };
    const draw = async (figure, geo) => {
      if (figure && geo) await loadGeo();
      const canvases = [...preview.querySelectorAll('canvas')];
      if (!figure) {
        plotly.purge(preview);
        release(canvases);
        return;
      }
      plotly.react(preview, figure).finally(() => release(canvases));
    };
    const activeTab = () => runtime.documents.active('chart');

    async function show() {
      const reply = await post('figure', {
        tab: activeTab()?.id ?? '',
        theme: theme()
      });
      if (reply.status === 'error') return;
      draw(reply.figure, reply.geo);
      previewStatus.textContent = reply.message;
    }

    //  long-polls %plot-web answers at the next change: the listing,
    //  drawn on the ship, and the named chart shown, which it answers
    //  stale once another chart or a document is shown
    async function listNamed(since) {
      const reply = await post('named', {since});
      if (reply.status === 'error') {
        setTimeout(() => listNamed(since), 5000);
        return;
      }
      if (reply.status === 'ok') {
        namedTree.innerHTML = reply.html;
        namedTree.setAttribute('aria-busy', 'false');
      }
      listNamed(reply.since ?? since);
    }

    async function watchNamed(name, rev) {
      watching = name;
      const reply = await post('watch', {name, rev, theme: theme()});
      if (reply.status === 'stale') return;
      if (reply.status === 'idle') return watchNamed(name, rev);
      previewStatus.textContent = reply.message;
      if (reply.status !== 'ok') {
        watching = null;
        return;
      }
      problem.hidden = true;
      draw(reply.figure, reply.geo);
      watchNamed(name, reply.rev);
    }

    async function run() {
      clearTimeout(timer);
      watching = null;
      const tab = activeTab();
      if (!tab) return;
      const editor = runtime.documents.editor('chart');
      runStatus.textContent = 'Running';
      cancelButton.disabled = false;
      const reply = await post('run', {
        tab: tab.id,
        path: tab.draft ? null : tab.path ?? null,
        text: editor.getSource(),
        theme: theme()
      });
      if (reply.status === 'stale') return;
      cancelButton.disabled = true;
      runStatus.textContent = reply.message;
      problem.hidden = reply.status !== 'error';
      problem.textContent = problem.hidden ? '' : reply.message;
      editor.setDiagnostic(reply.diagnostic);
      if (reply.figure) {
        draw(reply.figure, reply.geo);
        previewStatus.textContent = 'Ready';
      }
    }

    async function saveSettings() {
      const reply = await post('settings', {
        autoRun: autoRun.checked,
        limit: Number(limit.value),
        remoteTiles: remoteTiles.checked,
        remoteSymbols: remoteSymbols.checked
      });
      settingsState.textContent = reply.message;
    }

    const runtime = window.urui.runtime({
      onTheme: () => (watching ? watchNamed(watching, 0) : show()),
      documents: {chart: {
        afterActivate: () => {
          clearTimeout(timer);
          watching = null;
          runStatus.textContent = 'Ready';
          cancelButton.disabled = true;
          problem.hidden = true;
          runtime.documents.editor('chart')?.setDiagnostic(null);
          show();
        }
      }}
    });
    runtime.start(() => {});
    runtime.documents.editor('chart').onChange(() => {
      if (!autoRun.checked) return;
      clearTimeout(timer);
      timer = setTimeout(run, config.limits.renderDebounce);
    });
    runtime.shortcuts.register('run', run);
    runButton.addEventListener('click', run);
    //  files come from the ship; images need the drawn chart
    for (const format of ['json', 'html']) {
      byId(`plot-export-${format}`).addEventListener('click', () => {
        window.location.href =
          `${config.appId.base}/export.${format}?theme=${theme()}`;
      });
    }
    for (const format of ['png', 'svg']) {
      byId(`plot-export-${format}`).addEventListener('click', () => {
        if (!preview.data) return;
        plotly.downloadImage(preview, {format, filename: 'chart'});
      });
    }
    namedTree.addEventListener('click', (event) => {
      const button = event.target.closest('[data-name]');
      if (button) watchNamed(button.dataset.name, 0);
    });
    listNamed(null);
    cancelButton.addEventListener('click', () => {
      post('cancel', {tab: activeTab()?.id ?? ''});
    });
    for (const field of [autoRun, limit, remoteTiles, remoteSymbols]) {
      field.addEventListener('change', saveSettings);
    }
    new ResizeObserver(() => {
      if (preview.data) plotly.Plots.resize(preview);
    }).observe(preview);
    window.urui.boot({});
  })();
  '''
--
