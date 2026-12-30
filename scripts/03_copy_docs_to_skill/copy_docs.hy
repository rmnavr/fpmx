; pull the fpmx docs into this skill's docs/ folder
; run manually after the docs change in the fpmx repo

    (import pathlib)
    (import shutil)

    ; CONFIG:
    ; =================================

    ; dirs are relative to the /fpmx proj dir 
    (setv $DOC_NAMES [ "00_prelude_cheatsheet_table_view.md"
                       "01_prelude_cheatsheet_list_view.hy"
                       "02_prelude_macros.md"
                       "terminal.md"
                    ])
    (setv $SRC_DIR  (pathlib.Path "docs"))
    (setv $DEST_DIR (pathlib.Path "skill/fpmx/docs"))

    ; =================================

    (defn copy_doc [name]
        (setv src  (pathlib.Path $SRC_DIR  name))   
        (setv dest (pathlib.Path $DEST_DIR name))   
        (if (src.is_file)
            (do (shutil.copy2 src dest)
                (print "copied from /docs to /skill:" name))
            (print "not found in source:" name)))

    ; should be run from /fpmx dir
    ($DEST_DIR.mkdir :parents True :exist_ok True)
    (for [name $DOC_NAMES] (copy_doc name))
