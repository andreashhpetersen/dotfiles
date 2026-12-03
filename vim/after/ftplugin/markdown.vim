" Override of vim-markdown's Foldexpr_markdown (non-pythonic style).
"
" This runs after the plugin's own after/ftplugin/markdown.vim (~/.vim/after is
" last on 'runtimepath'), so the redefinition wins. The only change from the
" plugin is the `l1` check below: a line only counts as the text of a setext
" heading ("Title" over "---" / "===") if it is not blank. Without it, the blank
" line above a standalone '---' rule started a fold of its own.

function! s:is_mkdCode(lnum)
    let name = synIDattr(synID(a:lnum, 1, 0), 'name')
    return (name =~# '^mkd\%(Code$\|Snippet\)' || name !=# '' && name !~? '^\%(mkd\|html\)')
endfunction

if !get(g:, 'vim_markdown_folding_style_pythonic', 0)
    function! Foldexpr_markdown(lnum)
        let level = get(g:, 'vim_markdown_folding_level', 1)
        let l0 = a:lnum == 1 ? '' : getline(a:lnum - 1)

        " keep track of fenced code blocks
        if l0 =~# '````*' || l0 =~# '\~\~\~\~*'
            let b:fenced_block = !b:fenced_block
        elseif get(g:, 'vim_markdown_frontmatter', 0) == 1
            if b:front_matter == 1
                if l0 ==# '---'
                    let b:front_matter = 0
                endif
            elseif a:lnum == 2 && l0 ==# '---'
                let b:front_matter = 1
            endif
        endif

        if b:fenced_block == 1 || b:front_matter == 1
            return '='
        endif

        let l1 = getline(a:lnum)
        let l2 = getline(a:lnum + 1)
        if l1 !~# '^\s*$'
            if l2 =~# '^==\+\s*' && !s:is_mkdCode(a:lnum + 1)
                return '>1'
            elseif l2 =~# '^--\+\s*$' && !s:is_mkdCode(a:lnum + 1)
                return level >= 2 ? '>1' : '>2'
            endif
        endif

        if l1 =~# '^#' && !s:is_mkdCode(a:lnum)
            if level == 1 || matchend(l1, '^#\+') > level
                return a:lnum == line('$') ? matchend(l1, '^#\+') - 1 : -1
            else
                return 0
            endif
        endif

        if l0 =~# '^#' && !s:is_mkdCode(a:lnum - 1)
            return '>' . matchend(l0, '^#\+')
        endif
        return '='
    endfunction
endif

" Open files with top-level sections expanded: headings of the next level down
" stay visible, their bodies stay folded.
setlocal foldlevel=1
setlocal textwidth=80
setlocal formatoptions-=l
