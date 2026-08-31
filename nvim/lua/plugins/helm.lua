-- sets filetype=helm for chart template files so helm_ls attaches and the
-- gotmpl-in-yaml gets sane highlighting (plain yaml chokes on {{ }})
return {
  "towolf/vim-helm",
  ft = "helm",
}
