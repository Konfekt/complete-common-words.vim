if exists('g:loaded_complete_common_words_dict') || &compatible || !has('spell')
  finish
endif
let g:loaded_complete_common_words_dict = 1

let s:keepcpo = &cpo
set cpo&vim

scriptencoding utf-8

if !exists('g:common_words_dicts_dir')
  " Next to this plug-in, wherever a plug-in manager put it; else in the first
  " runtime path.
  let g:common_words_dicts_dir = expand('<sfile>:p:h:h') . '/dicts'
  if !isdirectory(g:common_words_dicts_dir)
    let g:common_words_dicts_dir = split(&runtimepath, ',')[0] . '/dicts'
  endif
endif

if !isdirectory(expand(g:common_words_dicts_dir))
  echohl WarningMsg
  echomsg 'complete-common-words: set g:common_words_dicts_dir to the folder'
        \ 'with the dictionary files or put them into' g:common_words_dicts_dir
  echohl None
  let &cpo = s:keepcpo
  unlet s:keepcpo
  finish
endif

" Prepend the common words of a language to the spell check dictionary.
function! s:Dict(lang) abort
  " Start from the dictionaries the buffer had before this plug-in touched them.
  if exists('b:common_words_dictionary')
    let &l:dictionary = b:common_words_dictionary
  else
    let b:common_words_dictionary = &l:dictionary
  endif

  " A buffer-local value replaces the global one, so words of the global
  " dictionaries are replaced by those of the built-in spell checker.
  let list = empty(&l:dictionary) ? [] : [&l:dictionary]
  let common = expand(g:common_words_dicts_dir) . '/' . a:lang . '_common.dict'
  if filereadable(common)
    call add(list, escape(common, ','))
  endif
  " Must come last to list more common words first.
  call add(list, 'spell')
  let &l:dictionary = join(list, ',')
  setlocal complete+=k
endfunction

function! SetCommonWordsDict(new_lang) abort
  let lang_pattern = '\v(^|,)\zs\a\a\ze(_\a\a)?($|,)'
  let new_lang = tolower(matchstr(a:new_lang, lang_pattern))
  if !empty(new_lang)
    call s:Dict(new_lang)
  endif
endfunction

function! s:Apply() abort
  if &spell && !empty(&spelllang) && !exists('b:common_words_explicit')
    call SetCommonWordsDict(&spelllang)
  endif
endfunction

augroup CommonWordsDict
  autocmd!
  if exists('##OptionSet')
    autocmd OptionSet spelllang
          \ let b:common_words_explicit = 1 |
          \ call SetCommonWordsDict(v:option_new)
    autocmd OptionSet spell call s:Apply()
  endif
  autocmd BufWinEnter * call s:Apply()
augroup END
if v:vim_did_enter
  call s:Apply()
endif

let &cpo = s:keepcpo
unlet s:keepcpo
