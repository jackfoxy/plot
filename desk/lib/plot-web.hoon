::  Plot browser shell. Domain rendering belongs here, not in urui.
::
/-  urui
/+  shell=urui-shell, ucss=urui-css, ujs=urui-js
/+  ucfg=urui-config, uace=urui-ace
|%
::
++  config
  ^-  app-config:urui
  %*  .  *app-config:urui
    app-id  [%plot 'Plot' '/apps/plot' 'plot.session.v1' 1]
    limits  [350 150 180 10 25 70 262.144]
    docs-root  `'/docs/d/plot/'
    ace-spec
      :*  '/apps/plot/ace'  'plotAceAssets'  '1.44.0'
          'ace/mode/text'  'ace/theme/github'  'ace/theme/monokai'
          ~  |
      ==
  ==
::
++  pane
  |=  [role=pane-role:urui id=@t title=@t]
  ^-  pane:urui
  :*  role  id  title  %read-only  ~
      :~  :*  %tabs  [~ & '']  %tabs
              ~[[%main title %fixed ~ ~[[%home title]] ~ | |]]
          ==
          [%head [~ & ''] [%heading `title ~ ~]]
          [%body [~ & ''] [%panel (cat 3 id '-body') ~ ~]]
      ==
  ==
::
++  spec
  ^-  shell-spec:urui
  :*  config
      :~  ;h1.app-title: Plot
      ==
      ~[help-button:shell]
      :*  (pane %reference 'explorer' 'Documents')
          (pane %editor 'editor-pane' 'Chart')
          (pane %result 'result-pane' 'Preview')
      ==
      help
      ~
      ~['/apps/plot/app.css']
      ~['/apps/plot/app.js']
      ~
      ~
  ==
::
++  help
  ^-  marl
  :~  ;section
        ;h3: About Plot
        ;p: Plot 0.1.0 — a plotting workbench for Urbit.
        ;p: Application skeleton. Chart editing and rendering are planned.
        ;p
          ;span: Credits: Plotly.NET — inspiration for the chart API.
          ;a
            =href  "https://plotly.net/"
            =target  "_blank"
            =rel  "noopener noreferrer"
            ; Plotly.NET
          ==
        ==
        ;p: Built with urui. Plot application code is MIT licensed.
        ;p: Third-party components retain their respective licenses.
      ==
  ==
::
++  page
  ^-  @t
  (crip (en-xml:html (build:shell spec)))
::
++  css
  ^-  @t
  (compose:ucss ~[%tokens %controls %shell %explorer %tabs %dialogs %responsive])
::
++  javascript
  ^-  @t
  (rap 3 ~[(emit:ucfg spec) core:ujs app-js])
::
++  ace-config-js
  ^-  @t
  (config-js:uace ace-spec.config)
::
++  app-js
  ^-  @t
    '''
  (() => {
    const runtime = window.urui.runtime({});
    runtime.start(() => {});
    window.urui.boot({});
  })();
  '''
--
