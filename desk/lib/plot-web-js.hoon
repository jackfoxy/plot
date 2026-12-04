::  plot-web-js: the workbench's browser glue
::
::    Only what needs the browser: Plotly.react and resize, the Run,
::    Cancel and auto-run timer, and posting requests. Every reply comes
::    from %plot-web ready to apply: a themed figure, the editor's
::    diagnostic, the status text, or `stale` for one to ignore.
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
    const config = window.urui.config;
    let timer;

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
    const draw = (figure) => {
      if (figure) Plotly.react(preview, figure);
      else Plotly.purge(preview);
    };
    const activeTab = () => runtime.documents.active('chart');

    async function show() {
      const reply = await post('figure', {
        tab: activeTab()?.id ?? '',
        theme: theme()
      });
      if (reply.status === 'error') return;
      draw(reply.figure);
      previewStatus.textContent = reply.message;
    }

    async function run() {
      clearTimeout(timer);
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
        draw(reply.figure);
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
      onTheme: () => show(),
      documents: {chart: {
        afterActivate: () => {
          clearTimeout(timer);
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
    cancelButton.addEventListener('click', () => {
      post('cancel', {tab: activeTab()?.id ?? ''});
    });
    for (const field of [autoRun, limit, remoteTiles, remoteSymbols]) {
      field.addEventListener('change', saveSettings);
    }
    new ResizeObserver(() => {
      if (preview.data) Plotly.Plots.resize(preview);
    }).observe(preview);
    window.urui.boot({});
  })();
  '''
--
