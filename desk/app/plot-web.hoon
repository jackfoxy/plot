::  %plot-web: Sail and HTTP boundary for Plot; owns /apps/plot.
::
::    The page is built on each GET, its Settings fields showing %plot's
::    settings. The other static assets go out through Eyre's response
::    cache with auth required, set again on every load. doc.toc is
::    answered here so it carries the docs hash. %plot binds no routes.
::
::    POST routes, JSON in and out:
::      /files     the urui file wire: chart documents under /charts
::      /run       run the editor's text; held open until the run's
::                 /result/[uid] fact, a newer run of the tab, a cancel,
::                 or +run-timeout
::      /cancel    stop a tab's open run
::      /figure    the tab now shown: its last good figure, themed
::      /settings  %plot's settings, answered when %plot acks them
::
::    A run's result is dropped, and its request answered stale, when a
::    newer run of its tab replaced it or another tab is now shown.
::    Nothing here is saved: open requests do not survive a reload.
::
/-  plot
/+  default-agent, dbug, server
/+  web=plot-web, ace-hoon=plot-ace-hoon, uhttp=urui-http, ufiles=urui-files
/*  ace-core    %js   /web/ace/ace/js
/*  ace-light   %js   /web/ace/theme-github/js
/*  ace-dark    %js   /web/ace/theme-monokai/js
/*  ace-beaut   %js   /web/ace/ext-beautify/js
/*  ace-prompt  %js   /web/ace/ext-prompt/js
/*  ace-search  %js   /web/ace/ext-searchbox/js
/*  ace-sets    %js   /web/ace/ext-settings-menu/js
/*  ace-vim     %js   /web/ace/keybinding-vim/js
/*  ace-lic     %txt  /web/ace/license/txt
/*  plotly-js   %js   /web/plotly/plotly/js
/*  plotly-lic  %txt  /web/plotly/license/txt
/*  docs-toc    %toc  /doc/toc
|%
+$  card  card:agent:gall
::
++  base  '/apps/plot'
::
++  text  'text/plain; charset=utf-8'
::
++  run-timeout  ~m5
::
++  respond
  |=  [eyre-id=@ta status=@ud body=@t]
  ^-  (list card)
  %+  give-simple-payload:app:server  eyre-id
  (respond:uhttp status text (as-octs:mimes:html body))
::
++  answer
  |=  [eyre-id=@ta status=@ud body=json]
  ^-  (list card)
  =/  type=@t  'application/json; charset=utf-8'
  %+  give-simple-payload:app:server  eyre-id
  (respond:uhttp status type (as-octs:mimes:html (en:json:html body)))
::
++  refuse
  ::  a 400 the browser shows as it shows a run's error
  ::
  |=  [eyre-id=@ta why=@t]
  ^-  (list card)
  (answer eyre-id 400 (message:web 'error' why))
::
++  pages
  ::  the page's two addresses, never cached
  ::
  ^-  (list @t)
  ~['' '/']
::
++  assets
  ::  Static browser assets, by suffix under +base; all are cached.
  ::
  ^-  (list [suffix=@t =asset:uhttp])
  =/  js=@t  'text/javascript; charset=utf-8'
  %+  turn
    :~  ['/app.js' js javascript:web]
        ['/app.css' 'text/css; charset=utf-8' css:web]
        ['/plotly.js' js plotly-js]
        ['/plotly-license.txt' text (of-wain:format plotly-lic)]
        ['/ace/ace.js' js ace-core]
        ['/ace/config.js' js ace-config-js:web]
        ['/ace/mode-hoon.js' js mode-js:ace-hoon]
        ['/ace/theme-github.js' js ace-light]
        ['/ace/theme-monokai.js' js ace-dark]
        ['/ace/ext-beautify.js' js ace-beaut]
        ['/ace/ext-prompt.js' js ace-prompt]
        ['/ace/ext-searchbox.js' js ace-search]
        ['/ace/ext-settings_menu.js' js ace-sets]
        ['/ace/keybinding-vim.js' js ace-vim]
        ['/ace/license.txt' text (of-wain:format ace-lic)]
    ==
  |=  [suffix=@t content-type=@t body=@t]
  [suffix content-type (as-octs:mimes:html body)]
::
++  cache
  ::  One Eyre cache entry per asset, served without poking the agent;
  ::  the page's entries are cleared, since it shows live settings.
  ::
  ^-  (list card)
  =/  set=(list card)
    %+  turn  assets
    |=  [suffix=@t =asset:uhttp]
    ^-  card
    =/  entry=cache-entry:eyre  [& %payload (respond:uhttp 200 asset)]
    [%pass /eyre/cache %arvo %e %set-response (cat 3 base suffix) `entry]
  =/  clear=(list card)
    %+  turn  pages
    |=  suffix=@t
    ^-  card
    [%pass /eyre/cache %arvo %e %set-response (cat 3 base suffix) ~]
  (weld clear set)
::
++  plot-command
  |=  [=wire our=ship =command:plot]
  ^-  card
  [%pass wire %agent [our %plot] %poke %plot-command !>(command)]
::
++  close
  ::  answer the open runs `pick` selects with `body`, and cancel them
  ::
  |=  $:  our=ship
          runs=(map @ta run-request:plot)
          pick=$-(run-request:plot ?)
          body=json
      ==
  ^-  [(list card) (map @ta run-request:plot)]
  =/  open=(list [uid=@ta req=run-request:plot])
    (skim ~(tap by runs) |=([@ta req=run-request:plot] (pick req)))
  =/  cards=(list card)
    %-  zing
    %+  turn  open
    |=  [uid=@ta req=run-request:plot]
    ^-  (list card)
    :-  (plot-command /stop/[uid] our [%cancel uid])
    (answer eyre-id.req 200 body)
  =/  kept=(map @ta run-request:plot)
    (malt (skip ~(tap by runs) |=([@ta req=run-request:plot] (pick req))))
  [cards kept]
::
++  finish
  ::  answer run uid with its result, if it is still open: stale unless
  ::  its tab is the one shown. A good figure is kept for the tab.
  ::
  |=  [bench=workbench:plot uid=@ta out=(each json (list located:plot))]
  ^-  [(list card) workbench:plot]
  =/  req  (~(get by runs.bench) uid)
  ?~  req  [~ bench]
  =/  [eyre-id=@ta tab=@t =theme:plot]  u.req
  =.  runs.bench  (~(del by runs.bench) uid)
  =?  shown.bench  ?=(%& -.out)  (remember:web shown.bench tab p.out)
  ?.  =(`tab active.bench)  [(answer eyre-id 200 stale:web) bench]
  [(answer eyre-id 200 (run-reply:web out theme)) bench]
--
%-  agent:dbug
=|  [files=(unit pending:ufiles) bench=workbench:plot]
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this     .
    default  ~(. (default-agent this %n) bowl)
::
++  on-init
  ^-  (quip card _this)
  :_  this
  [[%pass /eyre/connect %arvo %e %connect `/apps/plot dap.bowl] cache]
::
++  on-save  !>(~)
::
++  on-load
  ::  Nothing saved: rebind and refresh the cached assets.
  ::
  |=  old=vase
  ^-  (quip card _this)
  on-init
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  |^
  ?.  =(%handle-http-request mark)
    (on-poke:default mark vase)
  =+  !<([eyre-id=@ta req=inbound-request:eyre] vase)
  ::  unauthenticated requests arrive from a guest identity, not our
  ?.  &(authenticated.req =(src.bowl our.bowl))
    [(respond eyre-id 403 'forbidden') this]
  =/  raw=tape  (trip url.request.req)
  =/  query=(unit @ud)  (find "?" raw)
  =/  url=@t  (crip ?~(query raw (scag u.query raw)))
  ?:  =(%'GET' method.request.req)  [(get eyre-id url) this]
  ?.  =(%'POST' method.request.req)
    [(respond eyre-id 404 'not found') this]
  =/  size  (met 3 base)
  =/  route=@t  ?.(=(base (end [3 size] url)) '' (rsh [3 size] url))
  ?:  =('/files' route)
    =^  cards  files
      (handle:ufiles file-policy:web bowl eyre-id req files)
    [cards this]
  =/  body=(unit json)
    (biff body.request.req |=(=octs (de:json:html q.octs)))
  ?~  body  [(refuse eyre-id 'expected a JSON body') this]
  ?+  route  [(respond eyre-id 404 'not found') this]
    %'/run'       (start-run eyre-id u.body)
    %'/cancel'    (cancel-run eyre-id u.body)
    %'/figure'    (show-figure eyre-id u.body)
    %'/settings'  (save-settings eyre-id u.body)
  ==
  ::
  ++  get
    |=  [eyre-id=@ta url=@t]
    ^-  (list card)
    ?:  (lien pages |=(suffix=@t =(url (cat 3 base suffix))))
      =/  type=@t  'text/html; charset=utf-8'
      =/  path  /(scot %p our.bowl)/plot/(scot %da now.bowl)/settings/noun
      =/  now=settings:plot
        (fall (mole |.(.^(settings:plot %gx path))) *settings:plot)
      =/  page=@t  (page:web now)
      %+  give-simple-payload:app:server  eyre-id
      (respond:uhttp 200 type (as-octs:mimes:html page))
    ?:  =((cat 3 base '/doc.toc') url)
      =/  payload  (respond:uhttp 200 text (as-octs:mimes:html docs-toc))
      =/  hash  (mole |.(.^(@uvI %cz (en-beam byk.bowl /doc))))
      %+  give-simple-payload:app:server  eyre-id
      (docs-versioned:uhttp payload hash)
    ::  Cache misses (a query string, or before the cache is set) land here.
    =/  asset  (asset-route:uhttp base url assets)
    ?~  asset  (respond eyre-id 404 'not found')
    (give-simple-payload:app:server eyre-id (respond:uhttp 200 u.asset))
  ::
  ++  start-run
    ::  a newer run of the tab answers its open one stale
    ::
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  got  (parse-run:web body)
    ?~  got  [(refuse eyre-id 'bad run request') this]
    =/  [tab=@t =path text=@t =theme:plot]  u.got
    =/  uid=@ta  (scot %uv (sham eny.bowl))
    =/  same  |=(r=run-request:plot =(tab tab.r))
    =^  old  runs.bench  (close our.bowl runs.bench same stale:web)
    =.  runs.bench  (~(put by runs.bench) uid [eyre-id tab theme])
    =.  active.bench  `tab
    :_  this
    %+  weld  old
    ^-  (list card)
    :~  [%pass /run/[uid] %agent [our.bowl %plot] %watch /result/[uid]]
        (plot-command /start/[uid] our.bowl [%run uid path text])
        [%pass /timeout/[uid] %arvo %b %wait (add now.bowl run-timeout)]
    ==
  ::
  ++  cancel-run
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  tab  (parse-tab:web body)
    ?~  tab  [(refuse eyre-id 'bad cancel request') this]
    =/  same  |=(r=run-request:plot =(u.tab tab.r))
    =/  body=json  (message:web 'cancelled' 'Cancelled')
    =^  cards  runs.bench  (close our.bowl runs.bench same body)
    [(weld cards (answer eyre-id 200 body)) this]
  ::
  ++  show-figure
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  got  (parse-figure:web body)
    ?~  got  [(refuse eyre-id 'bad figure request') this]
    =.  active.bench  `tab.u.got
    :_  this
    (answer eyre-id 200 (figure-reply:web shown.bench u.got))
  ::
  ++  save-settings
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  got  (parse-settings:web body)
    ?~  got
      =/  why  'the CPU limit is a whole number of seconds, 1 to 60'
      [(refuse eyre-id why) this]
    :_  this
    ~[(plot-command /settings/[eyre-id] our.bowl [%settings u.got])]
  --
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?:  ?=([%http-response *] path)  `this
  (on-watch:default path)
::
++  on-leave
  ::  a client gone before its run's result: cancel the run
  ::
  |=  =path
  ^-  (quip card _this)
  ?.  ?=([%http-response @ ~] path)  `this
  =/  gone  |=(r=run-request:plot =(i.t.path eyre-id.r))
  =/  body  stale:web
  =^  cards  runs.bench  (close our.bowl runs.bench gone body)
  [cards this]
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:default wire sign)
      [%run @ ~]
    =/  uid  i.t.wire
    =/  out=(unit (each json (list located:plot)))
      ?+  -.sign  ~
          %watch-ack
        ?~  p.sign  ~
        `[%| ~[[/ 1 1 'Plot is not running']]]
      ::
          %fact
        ?.  ?=(%plot-update p.cage.sign)  ~
        =/  =update:plot  !<(update:plot q.cage.sign)
        ?.  ?=(%result -.update)  ~
        `result.update
      ==
    ?~  out  `this
    =^  cards  bench  (finish bench uid u.out)
    [cards this]
  ::
      [%start @ ~]
    ?.  ?=(%poke-ack -.sign)  `this
    ?~  p.sign  `this
    =/  out  [%| ~[[/ 1 1 'Plot refused the run']]]
    =^  cards  bench  (finish bench i.t.wire out)
    [cards this]
  ::
      [%stop @ ~]  `this
  ::
      [%settings @ ~]
    ?.  ?=(%poke-ack -.sign)  `this
    :_  this
    ?~  p.sign  (answer i.t.wire 200 (message:web 'ok' 'Saved'))
    (refuse i.t.wire 'Plot refused the settings')
  ==
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?:  ?=([%timeout @ ~] wire)
    =/  uid  i.t.wire
    ?.  (~(has by runs.bench) uid)  `this
    =/  out  [%| ~[[/ 1 1 'no result: the run timed out']]]
    =^  cards  bench  (finish bench uid out)
    [[(plot-command /stop/[uid] our.bowl [%cancel uid]) cards] this]
  =/  taken=(unit outcome:ufiles)
    (take:ufiles file-policy:web bowl wire sign-arvo files)
  ?^  taken
    =.  files  next.u.taken
    [cards.u.taken this]
  ?.  ?=([%eyre *] wire)  (on-arvo:default wire sign-arvo)
  ?.  ?=([%eyre %bound %.n *] sign-arvo)  `this
  %-  (slog leaf+"plot-web: {(trip base)} is bound by another agent" ~)
  `this
::
++  on-peek   on-peek:default
++  on-fail   on-fail:default
--
