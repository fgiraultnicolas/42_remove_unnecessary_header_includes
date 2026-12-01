# 42_remove_unnecessary_header_includes
removes header includes not needed according to the norm if you put them in all your .c files (libft)

usage :
chmod +x clean_includes.sh
./clean_includes.sh . --dry-run   # preview
./clean_includes.sh .             # apply (commit first so you can git diff / revert)
