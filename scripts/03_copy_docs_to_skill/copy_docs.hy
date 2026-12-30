; pull the fpmx docs into this skill's docs/ folder
; run manually after the docs change in the fpmx repo

    (import pathlib)
    (import shutil)

    ; CONFIG:
    ; =================================

    ; dirs are relative to the /fpmx proj dir 
    (setv $DOC_NAMES [ "01_prelude_full_ref (autogend).md"
                       "02_prelude_macros.md"
                       "03_prelude_oneliners_ref (autogend).hy"
                       "terminal.md"

                    ])
    (setv $SRC_DIR  (pathlib.Path "docs"))
    (setv $DEST_DIR (pathlib.Path "skill/fpmx/references"))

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
