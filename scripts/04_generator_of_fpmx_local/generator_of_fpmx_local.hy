
    (require fpmx.loader [load_fpmx])
    (load_fpmx "prelude")

    (import  os)
    (import  re)
    (import  shutil)
    (import  send2trash [send2trash])

    (import  termcolor [colored])
    (defn clrz_ [text] (colored text "blue" None))

; [F] get version in setup.py ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1

    (defn #^ str
        extract_version
        [ #^ str version_header
          #^ str file_content
        ]
        (re_find (sconcat version_header r"\s*=\s*'(.*?)'")
                 file_content
                 re.DOTALL))

; _____________________________________________________________________________/ }}}1
; [F] generate readme content (has CONFIG: header of README.md) ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1

    (defn #^ str
        generate_readme_content
        [ #^ str version
        ]
        (sconcat "\n" "This is local version of github.com/rmnavr/fpmx lib.\n"
                      "\n"
                      "Purpose of local version is to have stable fpmx \n"
                      "inside other projects until fpmx reaches stable relsease.\n"
                      "\n"
                      "This file was generated from local git version: " version
                      "\n"))

; _____________________________________________________________________________/ }}}1
; [F] patch inner imports ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1

    (defn #^ None
        rewrite_file_with_new_lib_name
        [ #^ str filename ;  'maybeM.hy'
          #^ str old      ; r'fpmx'
          #^ str new      ;  '_fpmx_local'
        ]
        "replaces 'fpmx' everywhere to '_fpmx_local', old should be regexed strings"
        (setv content_org (read_file filename))
        (setv content_new (re_sub old new content_org))
        (write_to_file filename content_new))

; _____________________________________________________________________________/ }}}1

; run from /fpmx dir, please
; [F] CONFIG ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\ {{{1

    (setv $SOURCE_FOLDER        "src/fpmx")
    (setv $LOCALS_FOLDER        "_etc/local_versions")

    (setv $SETUP_PY             "setup.py")
    (setv $SETUP_VERSION_HEADER "proj_version")

    ; v.1 = Normal:
    (setv $LOCAL_FOLDER_NAME    "fpmx_local")
    (setv $REPLACEMENTS         [ [r"fpmx\."       "fpmx_local."]
                                  [r"hy\.R\.fpmx/" "hy.R.fpmx_local/"]
                                ])

    ; v.2 = For wy-lang specifically:
    ; (setv $LOCAL_FOLDER_NAME    "wy.utils.fpmx_local")
    ; (setv $REPLACEMENTS         [ [r"fpmx\."       "wy.utils.fpmx_local."]
    ;                               [r"hy\.R\.fpmx/" "hy.R.wy/utils/fpmx_local/"]
    ;                             ])

    ; these files will be also patched with replacements
    (setv $FILES_TO_COPY        [ "__init__.py"
                                  "lenses.hy"
                                  "loader.hy"
                                  "prelude/__init__.py"
                                  "prelude/__init__macros.hy"
                                  "prelude/funcs.hy"
                                  "prelude/from_hyrule.hy"
                                  "prelude/macros.hy"
                                  "monads/maybeM.hy"
                                  "monads/resultM.hy"
                                  "monads/writerMaybeT.hy"
                                  "strict/types.hy"
                                  "strict/maybeM.hy"
                                  "strict/resultM.hy"
                                  "strict/writerMaybeT.hy"
                                  "term/colors.hy"
                                  "term/dotplot.hy"
                                ])

; _____________________________________________________________________________/ }}}1

    (setv _fpmx_version   (extract_version $SETUP_VERSION_HEADER (read_file $SETUP_PY)))
    (setv _target_folder  (sconcat $LOCALS_FOLDER "/" _fpmx_version "/" $LOCAL_FOLDER_NAME))

    (setv _sources (lmapm (sconcat $SOURCE_FOLDER "/" it) $FILES_TO_COPY))
    (setv _targets (lmapm (sconcat _target_folder "/" it) $FILES_TO_COPY))
    (setv _source_target_files_pairs (zip _sources _targets))

    (setv _target_readme  (sconcat _target_folder "/README.md"))
    (setv _readme_content (generate_readme_content _fpmx_version))

    ; remove local_version_v0.5.0 or smth if exists already (in case this script reruns)
    (when (os.path.exists _target_folder)
          (send2trash _target_folder)
          (print f"-- folder removed : {(clrz_ _target_folder)}"))

    (try ; -> make dirs
         (lmapm (os.makedirs (os.path.dirname it) :exist_ok True) _targets)
         (print f"-- created required subdirs in target folder")
         ; -> write readme file for local:
         (write_to_file _target_readme _readme_content)
         (print f"-- readme file written     : {(clrz_ _target_readme)}")
         ; -> copy and patch files:
         (for [[source target] _source_target_files_pairs]
              (shutil.copy2 source target)
              (rewrite_file_with_new_lib_name target #* (first  $REPLACEMENTS)) ; fpmx.
              (rewrite_file_with_new_lib_name target #* (second $REPLACEMENTS)) ; hy.R.fpmx/
              (print f"-- copied and patched file : {(clrz_ target)}"))
         ;
         (except [e Exception] (print e)))

