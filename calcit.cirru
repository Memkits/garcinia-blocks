
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states store.:states
              div
                {} $ :style $ .merge ui/global ui/row
                <> |TODO
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
          :schema $ quote $ Fn (reel.typed/State app.schema/Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require (respo-ui.core :as ui)
          respo.core :refer $ defcomp <> >> div
          app.config :refer $ dev?
          reel.comp.reel :refer $ comp-typed-reel
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} $ :storage-key |workflow
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            dispatch-resolved! op
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'dispatch-resolved! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch-resolved! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (js-ffi.shared/now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            listen-devtools! |k on-control!
            match
              storage-get $ .unwrap-or (get config/site :storage-key) |workflow
              (:some raw)
                dispatch-resolved! $ app.schema/Op :hydrate-storage $ schema/parse-stored-store raw
              (:none) &unit
            add-event-listener! |beforeunload $ fn (_event)
              fn-type $ Fn js-ffi.browser/EventHost (-> Unit) (:features :state)
              persist-storage!
            set-interval! persist-storage! 60000
            println "|App started."
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            .unwrap $ query-selector |.app
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control) (dispatch-resolved! control)
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! () (js/console.log |persist)
            storage-set!
              .unwrap-or (get config/site :storage-key) |workflow
              format-cirru-edn $ schema/encode-store $ :store @*reel
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                (js-cast hud! (Fn String String (-> Unit) (:features :js-ffi)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit) (:features :js-ffi)))
                , |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*reel on-control!
              , dispatch!
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools!
          reel.typed :as typed
          app.config :as config
          |./calcit.build-errors.mjs :default build-errors
          |bottom-tip :default hud!
          respo.ffi.browser :refer $ query-selector
          js-ffi.browser :refer $ storage-get storage-set! add-event-listener! set-interval!
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) String
            :hydrate-storage app.schema/Store
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp Op reel.typed/Control
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey respo.schema/StateValue
            :extensions $ Map Tag respo.schema/StateValue
          :schema $ quote StructDef
        'decode-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-store (raw)
            let
                fields $ decode-map-as raw $ Map Tag Dynamic
                raw-states $ decode-map-as
                  .unwrap $ &map:get fields :states
                  Map respo.schema/CoordKey Dynamic
                states $ foldl
                  .to-list $ keys raw-states
                  assert-type ({}) (Map respo.schema/CoordKey respo.schema/StateValue)
                  fn (acc k)
                    assoc acc k $ respo.schema/state-value $ .unwrap (&map:get raw-states k)
                ext-fields $ dissoc fields :states
                extensions $ foldl
                  .to-list $ keys ext-fields
                  assert-type ({}) (Map Tag respo.schema/StateValue)
                  fn (acc k)
                    assoc acc k $ respo.schema/state-value $ .unwrap (&map:get ext-fields k)
              Store :states states :extensions extensions
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:open :decode)
        'edn->state-value $ %{} 'CodeEntry
          :code $ quote $ defn edn->state-value (v)
            match v
              (:nil) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:tag s) (to-tag s)
              (:symbol s) s
              (:list xs) (map xs edn->state-value)
              (:set xs) (map xs edn->state-value)
              (:map m)
                foldl (.to-list m) ({})
                  fn (acc pair)
                    let
                        k $ edn->state-value $ .unwrap (get pair 0)
                        val $ edn->state-value $ .unwrap (get pair 1)
                      assoc acc k val
          :schema $ quote $ Fn EdnValue (-> respo.schema/StateValue)
        'encode-store $ %{} 'CodeEntry
          :code $ quote $ defn encode-store (store) (assoc store.:extensions :states store.:states)
          :schema $ quote $ Fn Store
            -> $ Map Tag respo.schema/StateValue
        'parse-stored-store $ %{} 'CodeEntry
          :code $ quote $ defn parse-stored-store (raw)
            match (edn:parse raw)
              (:ok edn)
                decode-store $ edn->state-value edn
              (:err msg) (raise msg)
          :schema $ quote $ Fn String (-> Store) (:open :decode)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :extensions ({}) :states $ {} $ :cursor ([])
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor data)
                assoc store :states $ update-state-map store.:states cursor data
              (:hydrate-storage data) data
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |typed-state-path)
            :code $ quote $ let
                original $ assoc app.schema/store :extensions $ {} (:legacy |keep)
                root $ updater original
                  app.schema/Op :states ([]) |root
                  , |id 0
                nested $ updater original
                  app.schema/Op :states ([] :panel |item 2) |nested
                  , |id 0
                leaf-branch $ respo.core/>>
                  respo.core/>>
                    respo.core/>> (:states nested) :panel
                    , |item
                  , 2
              assert= (Some |root)
                get (:states root) :data
              assert= (Some |nested) (get leaf-branch :data)
              assert= (:extensions original) (:extensions nested)
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require
          respo.cursor :refer $ update-state-map
