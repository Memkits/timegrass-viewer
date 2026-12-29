
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ reel :store
                states $ :states store
                cursor $ :cursor store
                state $ match (get states :data)
                  (:some raw) (read-editor-or-default raw)
                  (:none)
                    app.schema/EditorState :content | :list? false :data None :error None
                content $ :content state
              div
                {} $ :style $ .merge ui/fullscreen ui/column
                if (:list? state)
                  div
                    {} $ :style ui/expand
                    div ({})
                      button $ {} (:style ui/button) (:inner-text |Edit)
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ schema/Op :editor cursor $ assoc state :list? false
                    space-y 8
                    match (:data state)
                      (:some data)
                        Some $ comp-viewer data
                      (:none) None
                  div
                    {} $ :style $ .merge ui/global ui/expand ui/column
                    div
                      {} $ :style $ {} (:padding 8)
                      button $ {} (:style ui/button) (:inner-text |Read)
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          match
                            try-js $ match (edn:parse content)
                              (:ok parsed)
                                match parsed
                                  (:map _m)
                                    d! $ schema/Op :editor cursor $ -> state (assoc :list? true)
                                      assoc :data $ Some $ grab-info-from-edn parsed
                                      assoc :error None
                                  _ $ d! $ schema/Op :editor cursor
                                    assoc state :error $ Some |Expected-map
                              (:err message)
                                d! $ schema/Op :editor cursor $ assoc state :error (Some message)
                            (:ok _v) &unit
                            (:err message)
                              d! $ schema/Op :editor cursor $ -> state (assoc :list? false)
                                assoc :error $ Some message
                          , &unit
                    textarea $ {} (:value content) (:placeholder |Content)
                      :style $ .merge ui/expand ui/textarea $ {} (:height |420px) (:font-family ui/font-code) (:white-space |nowrap)
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ schema/Op :editor cursor $ assoc state :content
                          decode-map-as (:value e) 'String
                    space-x 8
                    match (:error state)
                      (:some error)
                        Some $ <> error $ {} (:color :red)
                      (:none) None
                if dev?
                  Some $ comp-controlled-reel reel ({}) on-control
                  , None
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :js-ffi :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-viewer $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-viewer (data)
            let
                from-day $ data :from-day
                days $ data :days
                grouped-tasks $ data :grouped-tasks
                grouped-notes $ data :grouped-notes
              list->
                {} $ :style $ {} (:padding "|4px 8px")
                ->
                  range $ inc days
                  map $ fn (idx)
                    let
                        the-day $ app.time/format-date from-day idx |YYYY-MM-DD
                      [] idx $ let
                          day-format the-day
                          day-with-week $ app.time/format-date from-day idx "|YYYY-MM-DD ddd"
                          day-tasks $ .unwrap-or (get grouped-tasks day-format) ([])
                          day-notes $ .unwrap-or (get grouped-notes day-format) ([])
                        div
                          {} $ :style $ .merge ui/column
                            {} (:display |inline-flex) (:width |14%) (:padding-right |20px) (:padding-left |8px) (:margin-bottom |16px)
                              :border-left $ str "|1px solid " $ hsl 0 0 80
                          <> day-with-week $ {} (:font-family ui/font-fancy)
                            :color $ hsl 0 0 70
                            :font-size 14
                            :font-weight |300
                          div
                            {} $ :style $ .merge ui/expand
                              {} $ :padding-left |8px
                            if
                              not $ empty? day-tasks
                              Some $ list->
                                {} $ :style style-list
                                -> day-tasks $ map-indexed $ fn (idx task)
                                  [] idx $ <> (task :text)
                                    {} (:display :block) (:font-size 13)
                              , None
                            if
                              not $ empty? day-notes
                              Some $ list->
                                {} $ :style style-list
                                -> day-notes $ map-indexed $ fn (idx note)
                                  [] idx $ <> (note :text)
                                    {}
                                      :color $ hsl 0 0 70
                                      :font-size 13
                              , None
          :schema $ quote $ Fn schema/Info (-> respo.schema/Component) (:features :js-ffi)
        'grab-info $ %{} 'CodeEntry
          :code $ quote $ defn grab-info (data)
            let
                tasks $ let
                    tasks-map $ match (&map:get data :tasks)
                      (:some v)
                        decode-map-as v $ Map Tag Dynamic
                      (:none)
                        assert-type ({}) (Map Tag Dynamic)
                    working $ match (get tasks-map :working)
                      (:some v)
                        decode-map-as v $ Map String Dynamic
                      (:none)
                        assert-type ({}) (Map String Dynamic)
                    finished $ match (get tasks-map :finished)
                      (:some v)
                        decode-map-as v $ Map String Dynamic
                      (:none)
                        assert-type ({}) (Map String Dynamic)
                  map-list-kv (.merge working finished)
                    fn (key value) (read-task-entry value)
                notes $ map-list-kv
                  match (&map:get data :notes)
                    (:some v)
                      decode-map-as v $ Map String Dynamic
                    (:none)
                      assert-type ({}) (Map String Dynamic)
                  fn (key value) (read-entry value)
                all-time $ .concat
                  map tasks $ fn (task) (task :time)
                  map notes $ fn (note) (note :time)
                from-day $ .unwrap-or (min all-time) 0
                to-day $ .unwrap-or (max all-time) 0
                days $ ceil $ / (- to-day from-day) (* 1000 60 60 24)
                grouped-tasks $ group-by tasks $ fn (task)
                  app.time/format-timestamp (task :time) 0 |YYYY-MM-DD
                grouped-notes $ group-by notes $ fn (note)
                  app.time/format-timestamp (note :time) 0 |YYYY-MM-DD
                weekday-index $ app.time/week-day from-day
              schema/Info :days (+ days weekday-index) :from-day
                app.time/format-timestamp from-day (- 0 weekday-index) |YYYY-MM-DD
                , :grouped-tasks grouped-tasks :grouped-notes grouped-notes
          :schema $ quote $ Fn (Map Tag V) (-> schema/Info) (:generics V) (:features :js-ffi) (:open :decode)
        'grab-info-from-edn $ %{} 'CodeEntry
          :code $ quote $ defn grab-info-from-edn (parsed)
            grab-info $ decode-map-as (schema/edn->state-value parsed) (Map Tag Dynamic)
          :schema $ quote $ Fn EdnValue (-> schema/Info) (:features :js-ffi) (:open :decode)
        'read-editor $ %{} 'CodeEntry
          :code $ quote $ defn read-editor (raw)
            let
                state $ decode-map-as raw $ Map Tag Dynamic
              app.schema/EditorState :content
                match (get state :content)
                  (:some c) (decode-map-as c 'String)
                  (:none) |
                , :list?
                  match (get state :list?)
                    (:some b) (decode-map-as b 'Bool)
                    (:none) false
                  , :data
                    match (get state :data)
                      (:some data)
                        match (try-decode-map-as data schema/Info)
                          (:ok info) (Some info)
                          (:err _)
                            match
                              try-decode-map-as data $ Map Tag Dynamic
                              (:ok _m)
                                Some $ read-info data
                              (:err _) None
                      (:none) None
                    , :error $ match (get state :error)
                      (:some error)
                        match (try-decode-map-as error String)
                          (:ok text) (Some text)
                          (:err _) None
                      (:none) None
          :schema $ quote $ Fn V (-> schema/EditorState) (:generics V) (:open :decode)
        'read-editor-or-default $ %{} 'CodeEntry
          :code $ quote $ defn read-editor-or-default (raw)
            match
              try-decode-map-as raw $ Map Tag Dynamic
              (:ok _m) (read-editor raw)
              (:err _)
                app.schema/EditorState :content | :list? false :data None :error None
          :schema $ quote $ Fn V (-> schema/EditorState) (:generics V) (:open :decode)
        'read-entry $ %{} 'CodeEntry
          :code $ quote $ defn read-entry (value)
            decode-map-as
              match (try-struct->map value)
                (:some m) m
                (:none) value
              , 'app.schema/Entry
          :schema $ quote $ Fn V (-> schema/Entry) (:generics V) (:open :decode)
        'read-groups $ %{} 'CodeEntry
          :code $ quote $ defn read-groups (groups read-item)
            filter-map-kv groups $ fn (day items)
              MapEntryDecision :keep day $ map items read-item
          :schema $ quote $ Fn
            Map String $ List T
            Fn T $ -> schema/Entry
            -> $ Map String $ List schema/Entry
            :generics T
        'read-info $ %{} 'CodeEntry
          :code $ quote $ defn read-info (value)
            struct-match value (schema/Info info info)
              _ _legacy $ let
                  data $ decode-map-as
                    match (try-struct->map value)
                      (:some m) m
                      (:none) value
                    Map Tag Dynamic
                schema/Info :from-day
                  match (get data :from-day)
                    (:some v) (decode-map-as v 'String)
                    (:none) |
                  , :days
                    match (get data :days)
                      (:some v) (decode-map-as v 'Number)
                      (:none) 0
                    , :grouped-tasks
                      match (get data :grouped-tasks)
                        (:some v)
                          read-groups
                            decode-map-as v $ Map String $ List Dynamic
                            , read-task-entry
                        (:none) ({})
                      , :grouped-notes $ match (get data :grouped-notes)
                        (:some v)
                          read-groups
                            decode-map-as v $ Map String $ List Dynamic
                            , read-entry
                        (:none) ({})
          :schema $ quote $ Fn V (-> schema/Info) (:generics V) (:open :decode)
        'read-task-entry $ %{} 'CodeEntry
          :code $ quote $ defn read-task-entry (value)
            match (try-struct->map value)
              (:some m) (read-entry m)
              (:none)
                let
                    task $ decode-map-as value $ Map Tag Dynamic
                  schema/Entry :text
                    match (get task :text)
                      (:some v) (decode-map-as v 'String)
                      (:none) |
                    , :time $ task-time task
          :schema $ quote $ Fn V (-> schema/Entry) (:generics V) (:open :decode)
        'style-list $ %{} 'CodeEntry
          :code $ quote $ def style-list
            {} $ :margin-bottom 4
          :schema $ quote $ Map Tag Number
        'task-time $ %{} 'CodeEntry
          :code $ quote $ defn task-time (task)
            match (&map:get task :finished-time)
              (:some finished)
                match (try-decode-map-as finished Number)
                  (:ok value) value
                  (:err _)
                    match (&map:get task :created-time)
                      (:some v) (decode-map-as v 'Number)
                      (:none) 0
              (:none)
                match (&map:get task :created-time)
                  (:some v) (decode-map-as v 'Number)
                  (:none) 0
          :schema $ quote $ Fn (Map Tag V) (-> Number) (:generics V)
          :tests $ []
            %{} 'TestEntry (:name |finished-wins)
              :code $ quote $ = 20
                task-time $ {} (:created-time 10) (:finished-time 20)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |created-fallback)
              :code $ quote $ = 10
                task-time $ {} $ :created-time 10
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp <> >> list-> div button textarea
          respo.comp.space :refer $ space-x space-y
          app.config :refer $ dev?
          app.schema :as schema
          reel.comp.reel :refer $ comp-controlled-reel
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css)
              :cdn-url |https://cos-sh.tiye.me/Memkits/timegrass-viewer/
              :title "|Timegrass Viewer"
              :icon |http://cdn.tiye.me/logo/memkits.png
              :storage-key |timegrass-viewer
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        '*storage-failed? $ %{} 'CodeEntry
          :code $ quote $ defref *storage-failed? false
          :schema $ quote $ Ref Bool
        'dispatch! $ %{} 'CodeEntry
          :doc "|Records an application operation received from Respo."
          :code $ quote $ defn dispatch! (op) (dispatch-resolved! op)
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'dispatch-resolved! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch-resolved! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (shared/now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            listen-devtools! |a on-control!
            js-ffi.browser/add-event-listener! |beforeunload $ fn (_) (persist-storage!)
            match (js-ffi.browser/storage-get |timegrass-viewer)
              (:some raw) (restore-storage! raw)
              (:none) &unit
            println |App-started.
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            match (js-ffi.browser/query-selector |.app)
              (:some el) (narrow-element el)
              (:none) (raise "|Missing .app mount target")
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control) (dispatch-resolved! control)
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            when-not @*storage-failed? $ js-ffi.browser/storage-set! |timegrass-viewer $ format-cirru-edn
              schema/write-store $ @*reel :store
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (clear-cache!)
            reset! *reel $ typed/refresh updater @*reel schema/store
            render-app!
            println |Code-updated.
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'restore-storage! $ %{} 'CodeEntry
          :code $ quote $ defn restore-storage! (raw)
            match
              try-js $ let
                  parsed $ match (edn:parse raw)
                    (:ok v) v
                    (:err msg) (raise msg)
                  restored $ match (schema/edn->state-value parsed)
                    (:some sv) (schema/read-store sv)
                    (:none) (raise "|Empty storage state")
                reset! *reel $ typed/record-op updater @*reel (schema/Op :hydrate-storage restored) (generate-id!) (shared/now-ms)
                reset! *storage-failed? false
                , &unit
              (:ok _v) &unit
              (:err _message)
                do (reset! *storage-failed? true)
                  reset! *reel $ typed/record-op updater @*reel
                    schema/Op :editor ([])
                      app.schema/EditorState :content | :list? false :data None :error $ Some "|存档加载失败，已暂停自动保存以保留原始值；请修复存档后重新加载。"
                    generate-id!
                    shared/now-ms
                  eprintln "|Storage restore failed; original value kept."
                  , &unit
            render-app!
            , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools!
          app.config :as config
          reel.typed :as typed
          js-ffi.shared :as shared
          respo.ffi.browser :refer $ narrow-element
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'EditorState $ %{} 'CodeEntry
          :code $ quote $ defstruct EditorState (:content String) (:list? Bool)
            :data $ Option app.schema/Info
            :error $ Option String
          :schema $ quote StructDef
        'Entry $ %{} 'CodeEntry
          :code $ quote $ defstruct Entry (:text String) (:time Number)
          :schema $ quote StructDef
        'Info $ %{} 'CodeEntry
          :code $ quote $ defstruct Info (:from-day String) (:days Number)
            :grouped-tasks $ Map String $ List app.schema/Entry
            :grouped-notes $ Map String $ List app.schema/Entry
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :editor (List respo.schema/CoordKey) app.schema/EditorState
            :hydrate-storage app.schema/Store
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp Op reel.typed/Control
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :cursor $ List respo.schema/CoordKey
            :states $ Map respo.schema/CoordKey app.schema/StoreNode
            :extra $ Map Tag app.schema/StoreNode
          :schema $ quote StructDef
        'StoreNode $ %{} 'CodeEntry
          :code $ quote $ defunion StoreNode Bool Number String Tag Symbol app.schema/Info (List app.schema/StoreNode) (Set app.schema/StoreNode) (Map app.schema/StoreNode app.schema/StoreNode)
          :schema $ quote UnionDef
        'as-store-node $ %{} 'CodeEntry
          :code $ quote $ defn as-store-node (x) x
          :schema $ quote $ Fn StoreNode (-> StoreNode)
        'decode-store-node $ %{} 'CodeEntry
          :code $ quote $ defn decode-store-node (v)
            match (try-decode-map-as v Bool)
              (:ok b)
                Some $ as-store-node b
              (:err _)
                match (try-decode-map-as v Number)
                  (:ok n)
                    Some $ as-store-node n
                  (:err _)
                    match (try-decode-map-as v String)
                      (:ok s)
                        Some $ as-store-node s
                      (:err _)
                        match (try-decode-map-as v Tag)
                          (:ok t)
                            Some $ as-store-node t
                          (:err _)
                            match (try-decode-map-as v Symbol)
                              (:ok sym)
                                Some $ as-store-node sym
                              (:err _)
                                match (try-decode-map-as v Info)
                                  (:ok info)
                                    Some $ as-store-node info
                                  (:err _)
                                    match
                                      try-decode-map-as v $ List Dynamic
                                      (:ok xs)
                                        Some $ as-store-node $ let
                                            init $ assert-type ([]) (List StoreNode)
                                          foldl xs init $ fn (acc item)
                                            match (decode-store-node item)
                                              (:some x) (conj acc x)
                                              (:none) acc
                                      (:err _)
                                        match
                                          try-decode-map-as v $ Set Dynamic
                                          (:ok xs)
                                            Some $ as-store-node $ let
                                                init $ assert-type (#{}) (Set StoreNode)
                                              foldl xs init $ fn (acc item)
                                                match (decode-store-node item)
                                                  (:some x) (include acc x)
                                                  (:none) acc
                                          (:err _)
                                            match
                                              try-decode-map-as v $ Map Dynamic Dynamic
                                              (:ok m)
                                                Some $ as-store-node $ .filter-map-kv m
                                                  fn (k val)
                                                    fn-type $ Fn Dynamic Dynamic $ -> (MapEntryDecision StoreNode StoreNode)
                                                    match (decode-store-node k)
                                                      (:some key)
                                                        match (decode-store-node val)
                                                          (:some sv) (MapEntryDecision :keep key sv)
                                                          (:none) (MapEntryDecision :drop)
                                                      (:none) (MapEntryDecision :drop)
                                              (:err _) None
          :schema $ quote $ Fn V
            -> $ Option StoreNode
            :generics V
            :open :decode
        'edn->state-value $ %{} 'CodeEntry
          :code $ quote $ defn edn->state-value (node)
            match node
              (:nil) None
              (:bool b)
                Some $ as-store-node b
              (:number n)
                Some $ as-store-node n
              (:string s)
                Some $ as-store-node s
              (:tag s)
                Some $ as-store-node $ to-tag s
              (:symbol s)
                Some $ as-store-node $ turn-symbol s
              (:list xs)
                Some $ as-store-node $ let
                    init $ assert-type ([]) (List StoreNode)
                  foldl xs init $ fn (acc item)
                    match (edn->state-value item)
                      (:some v) (conj acc v)
                      (:none) acc
              (:set xs)
                Some $ as-store-node $ let
                    init $ assert-type (#{}) (Set StoreNode)
                  foldl xs init $ fn (acc item)
                    match (edn->state-value item)
                      (:some v) (include acc v)
                      (:none) acc
              (:map m)
                Some $ as-store-node $ .filter-map-kv m
                  fn (k v)
                    fn-type $ Fn EdnValue EdnValue $ -> (MapEntryDecision StoreNode StoreNode)
                    match (edn->state-value k)
                      (:some key)
                        match (edn->state-value v)
                          (:some sv) (MapEntryDecision :keep key sv)
                          (:none) (MapEntryDecision :drop)
                      (:none) (MapEntryDecision :drop)
          :schema $ quote $ Fn EdnValue
            -> $ Option StoreNode
        'read-store $ %{} 'CodeEntry
          :code $ quote $ defn read-store (value)
            let
                root $ decode-map-as value $ Map Tag Dynamic
                states-raw $ match (get root :states)
                  (:some raw)
                    decode-map-as raw $ Map respo.schema/CoordKey Dynamic
                  (:none)
                    assert-type ({}) (Map respo.schema/CoordKey Dynamic)
                cursor $ match (get states-raw :cursor)
                  (:some raw-cursor)
                    decode-map-as raw-cursor $ List respo.schema/CoordKey
                  (:none) ([])
                states $ .filter-map-kv (dissoc states-raw :cursor)
                  fn (k v)
                    fn-type $ Fn respo.schema/CoordKey Dynamic $ -> (MapEntryDecision respo.schema/CoordKey StoreNode)
                    match (decode-store-node v)
                      (:some sv) (MapEntryDecision :keep k sv)
                      (:none) (MapEntryDecision :drop)
                extra $ .filter-map-kv (dissoc root :states)
                  fn (k v)
                    fn-type $ Fn Tag Dynamic $ -> (MapEntryDecision Tag StoreNode)
                    match (decode-store-node v)
                      (:some sv) (MapEntryDecision :keep k sv)
                      (:none) (MapEntryDecision :drop)
              Store :cursor cursor :states states :extra extra
          :schema $ quote $ Fn V (-> Store) (:generics V) (:open :decode)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :cursor ([]) :states ({}) :extra $ {}
          :schema $ quote Store
        'write-store $ %{} 'CodeEntry
          :code $ quote $ defn write-store (store)
            assoc (:extra store) :states $ assoc (:states store) :cursor $ :cursor store
          :schema $ quote $ Fn Store
            -> $ Map Tag StoreNode
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.time $ %{} 'FileEntry
      :defs $ {}
        'format-date $ %{} 'CodeEntry
          :code $ quote $ defn format-date (value offset pattern)
            let
                fmt $ js-cast formatTime $ Fn String Number String (-> String) (:features :js-ffi)
              fmt value offset pattern
          :schema $ quote $ Fn String Number String (-> String) (:features :js-ffi)
        'format-timestamp $ %{} 'CodeEntry
          :code $ quote $ defn format-timestamp (value offset pattern)
            let
                fmt $ js-cast formatTime $ Fn Number Number String (-> String) (:features :js-ffi)
              fmt value offset pattern
          :schema $ quote $ Fn Number Number String (-> String) (:features :js-ffi)
        'week-day $ %{} 'CodeEntry
          :code $ quote $ defn week-day (value)
            let
                wd $ js-cast weekDay $ Fn Number (-> Number) (:features :js-ffi)
              wd value
          :schema $ quote $ Fn Number (-> Number) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.time $ :require
          |../time.mjs :refer $ formatTime weekDay
    'app.updater $ %{} 'FileEntry
      :defs $ {}
        'update-state-node $ %{} 'CodeEntry
          :code $ quote $ defn update-state-node (node cursor new-state)
            let
                branch $ match node
                  (Map m) m
                  _ $ {}
              match (.first cursor)
                (:none) (assoc branch :data new-state)
                (:some key)
                  let
                      child $ match (get branch key)
                        (:none) ({})
                        (:some sv) sv
                    assoc branch key $ update-state-node child (.rest cursor) new-state
          :schema $ quote $ Fn app.schema/StoreNode (List respo.schema/CoordKey) app.schema/StoreNode (-> app.schema/StoreNode)
        'update-states $ %{} 'CodeEntry
          :code $ quote $ defn update-states (states cursor new-state)
            match (.first cursor)
              (:none) (assoc states :data new-state)
              (:some key)
                let
                    branch $ match (get states key)
                      (:none) ({})
                      (:some node) node
                  assoc states key $ update-state-node branch (.rest cursor) new-state
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StoreNode) (List respo.schema/CoordKey) app.schema/StoreNode
            -> $ Map respo.schema/CoordKey app.schema/StoreNode
        'updater $ %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:editor cursor state)
                let
                    empty-wire $ assert-type ({}) (Map app.schema/StoreNode app.schema/StoreNode)
                    base $ -> empty-wire
                      assoc :content $ :content state
                      assoc :list? $ :list? state
                    with-data $ match (:data state)
                      (:some data) (assoc base :data data)
                      (:none) base
                    wire $ match (:error state)
                      (:some error) (assoc with-data :error error)
                      (:none) with-data
                  assoc store :states $ update-states (:states store) cursor wire
              (:hydrate-storage data) data
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |hydrate-storage)
            :code $ quote $ let
                null-node $ app.schema/edn->state-value $ EdnValue :nil
                kept-node $ match
                  app.schema/edn->state-value $ EdnValue :string |preserved
                  (:some v) v
                  (:none) (app.schema/as-store-node |)
                saved $ {}
                  :states $ {}
                    :cursor $ [] :editor 1
                    :legacy false
                  :marker |saved
                hydrated $ updater app.schema/store
                  app.schema/Op :hydrate-storage $ app.schema/read-store saved
                  , |id 0
              assert= None null-node
              assert= ([] :editor 1) (:cursor hydrated)
              assert= saved $ app.schema/write-store hydrated
              let
                  states $ {} $ :keep kept-node
                  base $ assoc app.schema/store :states states
                  editor $ app.schema/EditorState :content |hello :list? false :data None :error None
                  wire $ {} (:content |hello) (:list? false)
                  root $ updater base
                    app.schema/Op :editor ([]) editor
                    , |id 0
                  panel $ updater base
                    app.schema/Op :editor ([] :panel) editor
                    , |id 0
                  nested $ updater base
                    app.schema/Op :editor ([] :panel 7) editor
                    , |id 0
                assert= (:states root)
                  {} (:keep |preserved) (:data wire)
                assert= (:states panel)
                  {} (:keep |preserved)
                    :panel $ {} $ :data wire
                assert= (:states nested)
                  {} (:keep |preserved)
                    :panel $ {} $ 7
                      {} $ :data wire
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require (respo.cursor :as cursor)
