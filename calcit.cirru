
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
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
                          d! $ schema/Op :editor cursor $ assoc state :list? false
                    space-y 8
                    match (:data state)
                      (:some data) (comp-viewer data)
                      (:none) &unit
                  div
                    {} $ :style $ .merge ui/global ui/expand ui/column
                    div
                      {} $ :style $ {} (:padding 8)
                      button $ {} (:style ui/button) (:inner-text |Read)
                        :on-click $ fn (e d!)
                          try
                            match (try-parse-cirru-edn content)
                              (:ok parsed)
                                if
                                  .ok? $ try-decode-map-as parsed $ Map Dynamic Dynamic
                                  d! $ schema/Op :editor cursor $ -> state (assoc :list? true)
                                    assoc :data $ Some $ grab-info
                                      decode-map-as parsed $ Map Tag Dynamic
                                    assoc :error None
                                  d! $ schema/Op :editor cursor $ assoc state :error (Some |Expected-map)
                              (:err message)
                                d! $ schema/Op :editor cursor $ assoc state :error (Some message)
                            fn (message)
                              d! $ schema/Op :editor cursor $ -> state (assoc :list? false)
                                assoc :error $ Some message
                              , &unit
                          , &unit
                    textarea $ {} (:value content) (:placeholder |Content)
                      :style $ .merge ui/expand ui/textarea $ {} (:height |420px) (:font-family ui/font-code) (:white-space |nowrap)
                      :on-input $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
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
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :state)
            -> respo.schema/Component
            :features :js-ffi :state
        'comp-viewer $ %{} 'CodeEntry (:doc |)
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
          :examples $ []
          :schema $ quote $ Fn schema/Info (-> respo.schema/Component) (:features :js-ffi)
        'grab-info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn grab-info (data)
            let
                tasks $ let
                    tasks-map $ decode-map-as
                      .unwrap $ &map:get data :tasks
                      Map Tag Dynamic
                    working $ decode-map-as
                      .unwrap $ get tasks-map :working
                      Map String Dynamic
                    finished $ decode-map-as
                      .unwrap $ get tasks-map :finished
                      Map String Dynamic
                  map-list-kv (.merge working finished)
                    fn (key value) (read-task-entry value)
                notes $ map-list-kv
                  decode-map-as
                    .unwrap $ &map:get data :notes
                    Map String Dynamic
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
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> schema/Info) (:generics V) (:features :js-ffi)
        'read-editor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-editor (raw)
            let
                state $ decode-map-as raw $ Map Tag Dynamic
              app.schema/EditorState :content
                decode-map-as
                  .unwrap $ get state :content
                  , 'String
                , :list?
                  decode-map-as
                    .unwrap $ get state :list?
                    , 'Bool
                  , :data
                    match (get state :data)
                      (:some data)
                        if (nil? data) None $ Some $ read-info data
                      (:none) None
                    , :error $ match (get state :error)
                      (:some error)
                        match (try-decode-map-as error String)
                          (:ok text) (Some text)
                          (:err _) None
                      (:none) None
          :examples $ []
          :schema $ quote $ Fn V (-> schema/EditorState) (:generics V) (:open :decode)
        'read-editor-or-default $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-editor-or-default (raw)
            if (nil? raw)
              app.schema/EditorState :content | :list? false :data None :error None
              read-editor raw
          :examples $ []
          :schema $ quote $ Fn V (-> schema/EditorState) (:generics V) (:open :decode)
        'read-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-entry (value)
            decode-map-as
              if (struct? value) (&struct:to-map value) value
              , 'app.schema/Entry
          :examples $ []
          :schema $ quote $ Fn V (-> schema/Entry) (:generics V) (:open :decode)
        'read-groups $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-groups (groups read-item)
            filter-map-kv groups $ fn (day items)
              MapEntryDecision :keep day $ map items read-item
          :examples $ []
          :schema $ quote $ Fn
            Map String $ List T
            Fn T $ -> schema/Entry
            -> $ Map String $ List schema/Entry
            :generics T
        'read-info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-info (value)
            struct-match value (schema/Info info info)
              _ _legacy $ let
                  data $ decode-map-as
                    if (struct? value) (&struct:to-map value) value
                    Map Tag Dynamic
                schema/Info :from-day
                  decode-map-as
                    .unwrap $ get data :from-day
                    , 'String
                  , :days
                    decode-map-as
                      .unwrap $ get data :days
                      , 'Number
                    , :grouped-tasks
                      read-groups
                        decode-map-as
                          .unwrap $ get data :grouped-tasks
                          Map String $ List Dynamic
                        , read-task-entry
                      , :grouped-notes $ read-groups
                        decode-map-as
                          .unwrap $ get data :grouped-notes
                          Map String $ List Dynamic
                        , read-entry
          :examples $ []
          :schema $ quote $ Fn V (-> schema/Info) (:generics V) (:open :decode)
        'read-task-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-task-entry (value)
            if (struct? value) (read-entry value)
              let
                  task $ decode-map-as value $ Map Tag Dynamic
                schema/Entry :text
                  decode-map-as
                    .unwrap $ get task :text
                    , 'String
                  , :time $ task-time task
          :examples $ []
          :schema $ quote $ Fn V (-> schema/Entry) (:generics V) (:open :decode)
        'style-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-list
            {} $ :margin-bottom 4
          :examples $ []
          :schema $ quote $ Map Tag Number
        'task-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn task-time (task)
            match (&map:get task :finished-time)
              (:some finished)
                match (try-decode-map-as finished Number)
                  (:ok value) value
                  (:err _)
                    decode-map-as
                      .unwrap $ &map:get task :created-time
                      , 'Number
              (:none)
                decode-map-as
                  .unwrap $ &map:get task :created-time
                  , 'Number
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> Number) (:generics V)
          :tests $ []
            %{} 'TestEntry (:name |finished-wins)
              :code $ quote $ = 20
                task-time $ {} (:created-time 10) (:finished-time 20)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |created-fallback)
              :code $ quote $ = 10
                task-time $ {} (:created-time 10) (:finished-time nil)
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> list-> div button textarea
            respo.comp.space :refer $ space-x space-y
            app.config :refer $ dev?
            app.schema :as schema
            reel.comp.reel :refer $ comp-controlled-reel
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css)
              :cdn-url |https://cos-sh.tiye.me/Memkits/timegrass-viewer/
              :title "|Timegrass Viewer"
              :icon |http://cdn.tiye.me/logo/memkits.png
              :storage-key |timegrass-viewer
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        '*storage-failed? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *storage-failed? false
          :examples $ []
          :schema $ quote $ Ref Bool
        'dispatch! $ %{} 'CodeEntry
          :doc "|Records an application operation received from Respo."
          :code $ quote $ defn dispatch! (op) (dispatch-resolved! op)
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :state)
        'dispatch-resolved! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-resolved! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (shared/now-ms)
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            add-watch! *reel :changes $ fn (r p) (render-app!)
            listen-devtools! |a on-control!
            js-ffi.browser/add-event-listener! |beforeunload $ fn (_) (persist-storage!)
            match (js-ffi.browser/storage-get |timegrass-viewer)
              (:some raw) (restore-storage! raw)
              (:none) &unit
            println |App-started.
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            narrow-element $ .unwrap $ js-ffi.browser/query-selector |.app
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control) (dispatch-resolved! control)
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            when-not @*storage-failed? $ js-ffi.browser/storage-set! |timegrass-viewer $ format-cirru-edn
              schema/write-store $ @*reel :store
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (remove-watch! *reel :changes) (clear-cache!)
            add-watch! *reel :changes $ fn (r p) (render-app!)
            reset! *reel $ typed/refresh updater @*reel schema/store
            println |Code-updated.
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'restore-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn restore-storage! (raw)
            try
              let
                  restored $ schema/read-store $ parse-cirru-edn raw
                reset! *reel $ typed/record-op updater @*reel (schema/Op :hydrate-storage restored) (generate-id!) (shared/now-ms)
                reset! *storage-failed? false
                , &unit
              fn (message) (reset! *storage-failed? true)
                reset! *reel $ typed/record-op updater @*reel
                  schema/Op :editor ([])
                    app.schema/EditorState :content | :list? false :data None :error $ Some "|存档加载失败，已暂停自动保存以保留原始值；请修复存档后重新加载。"
                  generate-id!
                  shared/now-ms
                eprintln "|Storage restore failed; original value kept."
                , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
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
        'EditorState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct EditorState (:content String) (:list? Bool)
            :data $ Option app.schema/Info
            :error $ Option String
          :examples $ []
          :schema $ quote StructDef
        'Entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Entry (:text String) (:time Number)
          :examples $ []
          :schema $ quote StructDef
        'Info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Info (:from-day String) (:days Number)
            :grouped-tasks $ Map String $ List app.schema/Entry
            :grouped-notes $ Map String $ List app.schema/Entry
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :editor (List respo.schema/CoordKey) app.schema/EditorState
            :hydrate-storage app.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ResolvedOp Op reel.typed/Control
          :examples $ []
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :cursor $ List respo.schema/CoordKey
            :states $ Map respo.schema/CoordKey Dynamic
            :extra $ Map Tag Dynamic
          :examples $ []
          :schema $ quote StructDef
        'read-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-store (value)
            let
                root $ decode-map-as value $ Map Tag Dynamic
                states $ decode-map-as
                  .unwrap $ get root :states
                  Map respo.schema/CoordKey Dynamic
                cursor $ decode-map-as
                  .unwrap-or (get states :cursor) ([])
                  List respo.schema/CoordKey
              Store :cursor cursor :states (dissoc states :cursor) :extra $ dissoc root :states
          :examples $ []
          :schema $ quote $ Fn V (-> Store) (:generics V)
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :cursor ([]) :states ({}) :extra $ {}
          :examples $ []
          :schema $ quote Store
        'write-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn write-store (store)
            assoc (:extra store) :states $ assoc (:states store) :cursor $ :cursor store
          :examples $ []
          :schema $ quote $ Fn Store
            -> $ Map Tag Dynamic
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.time $ %{} 'FileEntry
      :defs $ {}
        'format-date $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-date (value offset pattern)
            decode-map-as (formatTime value offset pattern) 'String
          :examples $ []
          :schema $ quote $ Fn String Number String (-> String) (:features :js-ffi)
        'format-timestamp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-timestamp (value offset pattern)
            decode-map-as (formatTime value offset pattern) 'String
          :examples $ []
          :schema $ quote $ Fn Number Number String (-> String) (:features :js-ffi)
        'week-day $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn week-day (value)
            decode-map-as (weekDay value) 'Number
          :examples $ []
          :schema $ quote $ Fn Number (-> Number) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.time
          :require $ |../time.mjs :refer $ formatTime weekDay
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:editor cursor state)
                let
                    base $ {}
                      :content $ :content state
                      :list? $ :list? state
                      :data nil
                      :error nil
                    with-data $ match (:data state)
                      (:some data) (assoc base :data data)
                      (:none) base
                    wire $ match (:error state)
                      (:some error) (assoc with-data :error error)
                      (:none) with-data
                  assoc store :states $ cursor/update-state-map (:states store) cursor wire
              (:hydrate-storage data) data
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |hydrate-storage)
            :code $ quote $ let
                saved $ {}
                  :states $ {}
                    :cursor $ [] :editor 1
                    :data nil
                    :legacy false
                  :marker |saved
                hydrated $ updater app.schema/store
                  app.schema/Op :hydrate-storage $ app.schema/read-store saved
                  , |id 0
              assert= ([] :editor 1) (:cursor hydrated)
              assert= saved $ app.schema/write-store hydrated
              let
                  states $ {} (:keep |preserved) (:panel nil)
                  base $ assoc app.schema/store :states states
                  editor $ app.schema/EditorState :content |hello :list? false :data None :error None
                  wire $ {} (:content |hello) (:list? false) (:data nil) (:error nil)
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
                  {} (:keep |preserved) (:panel nil) (:data wire)
                assert= (:states panel)
                  {} (:keep |preserved)
                    :panel $ {} $ :data wire
                assert= (:states nested)
                  {} (:keep |preserved)
                    :panel $ {} $ 7
                      {} $ :data wire
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require $ respo.cursor :as cursor
