; extends

((call_expression
   function: (identifier) @_name
   arguments: (template_string) @injection.content)
 (#any-of? @_name "css" "keyframes" "injectGlobal")
 (#set! injection.language "css")
 (#offset! @injection.content 0 1 0 -1))

((call_expression
   function: (member_expression object: (identifier) @_object)
   arguments: (template_string) @injection.content)
 (#eq? @_object "styled")
 (#set! injection.language "css")
 (#offset! @injection.content 0 1 0 -1))
