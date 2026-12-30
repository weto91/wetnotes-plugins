var __create=Object.create;var __defProp=Object.defineProperty;var __getOwnPropDesc=Object.getOwnPropertyDescriptor;var __getOwnPropNames=Object.getOwnPropertyNames;var __getProtoOf=Object.getPrototypeOf,__hasOwnProp=Object.prototype.hasOwnProperty;var __commonJS=(cb,mod)=>function(){return mod||(0,cb[__getOwnPropNames(cb)[0]])((mod={exports:{}}).exports,mod),mod.exports};var __copyProps=(to,from,except,desc)=>{if(from&&typeof from=="object"||typeof from=="function")for(let key of __getOwnPropNames(from))!__hasOwnProp.call(to,key)&&key!==except&&__defProp(to,key,{get:()=>from[key],enumerable:!(desc=__getOwnPropDesc(from,key))||desc.enumerable});return to};var __toESM=(mod,isNodeMode,target)=>(target=mod!=null?__create(__getProtoOf(mod)):{},__copyProps(isNodeMode||!mod||!mod.__esModule?__defProp(target,"default",{value:mod,enumerable:!0}):target,mod));var require_language=__commonJS({"host:@codemirror/language"(exports,module){module.exports=globalThis.__wetnotes("@codemirror/language")}});var import_language=__toESM(require_language(),1);var dart_default=`(identifier) @variable
(type_identifier) @type
(void_type) @type.builtin
(class_definition name: (identifier) @type)
(function_signature name: (identifier) @function)
((identifier) @function . (selector (argument_part)))
(annotation name: (identifier) @attribute)
(formal_parameter name: (identifier) @variable.parameter)
["import" "export" "class" "extends" "implements" "with" "mixin" "enum" "if" "else" "for" "while" "do" "switch" "case" "default" "return" "await" "async" "new" "try" "catch" "finally" "throw" "in" "is" "as" "static" "abstract" "get" "set" "library" "part" "extension" "on" "typedef" "yield"] @keyword
(final_builtin) @keyword
(const_builtin) @keyword
(this) @constant.builtin
(super) @constant.builtin
[(true) (false) (null_literal)] @constant.builtin
[(decimal_integer_literal) (decimal_floating_point_literal) (hex_integer_literal)] @number
(string_literal) @string
(template_substitution) @embedded
(comment) @comment
(documentation_comment) @comment
`;var elixir_default=`(identifier) @variable
(alias) @type
(call target: (identifier) @function)
(call target: (dot right: (identifier) @function))
((call target: (identifier) @keyword) (#any-of? @keyword "def" "defp" "defmodule" "defmacro" "defmacrop" "defstruct" "defprotocol" "defimpl" "defguard" "defdelegate" "use" "import" "alias" "require" "if" "unless" "case" "cond" "with" "for" "receive" "try" "raise" "quote" "unquote" "super"))
["do" "end" "fn" "when" "and" "or" "not" "in" "rescue" "catch" "after" "else"] @keyword
(unary_operator operand: (call target: (identifier) @attribute))
[(atom) (quoted_atom) (keyword) (quoted_keyword)] @string.special.key
[(boolean) (nil)] @constant.builtin
[(integer) (float) (char)] @number
[(string) (charlist) (sigil)] @string
(escape_sequence) @string.escape
(interpolation) @embedded
(comment) @comment
`;var objc_default=`(identifier) @variable
[(primitive_type) (type_identifier) (type_name)] @type
(class_interface . (identifier) @type)
(class_implementation . (identifier) @type)
(message_expression method: (identifier) @function)
(call_expression function: (identifier) @function)
(method_definition (identifier) @function)
(method_declaration (identifier) @function)
(function_declarator declarator: (identifier) @function)
(field_identifier) @property
["if" "else" "for" "while" "do" "switch" "case" "default" "return" "break" "continue" "struct" "enum" "union" "typedef" "sizeof" "static" "const" "extern" "goto" "@interface" "@implementation" "@end" "@property" "#import" "#include" "#define" "#if" "#ifdef" "#ifndef" "#endif" "#else"] @keyword
(number_literal) @number
[(string_literal) (system_lib_string) (char_literal)] @string
(comment) @comment
`;var ocaml_default=`(value_name) @variable
(value_pattern) @variable.parameter
(let_binding pattern: (value_name) @function (parameter))
(application_expression function: (value_path (value_name) @function))
[(module_name) (type_constructor) (constructor_name)] @type
(field_name) @property
["let" "rec" "in" "match" "with" "function" "fun" "if" "then" "else" "type" "of" "open" "module" "struct" "sig" "end" "begin" "and" "when" "as" "try" "for" "while" "do" "done" "to" "downto" "exception" "include" "val" "external" "mutable" "object" "class" "method" "new" "lazy" "assert"] @keyword
(boolean) @constant.builtin
(number) @number
[(string) (character)] @string
(comment) @comment
`;var solidity_default=`(identifier) @variable
(primitive_type) @type.builtin
(user_defined_type (identifier) @type)
(contract_declaration name: (identifier) @type)
(event_definition name: (identifier) @type)
(function_definition name: (identifier) @function)
(call_expression function: (identifier) @function)
(emit_statement name: (identifier) @function)
(parameter name: (identifier) @variable.parameter)
(state_variable_declaration name: (identifier) @property)
["pragma" "contract" "interface" "library" "is" "function" "returns" "return" "event" "emit" "mapping" "if" "else" "for" "while" "do" "struct" "enum" "modifier" "constructor" "import" "using" "new" "try" "catch" "assembly" "error"] @keyword
[(visibility) (state_mutability)] @keyword
[(number_literal) (solidity_version)] @number
(string) @string
(comment) @comment
`;var zig_default=`(identifier) @variable
(builtin_type) @type.builtin
(builtin_identifier) @function.builtin
(function_declaration name: (identifier) @function)
(call_expression function: (identifier) @function)
(call_expression function: (field_expression member: (identifier) @function))
(field_expression member: (identifier) @property)
(container_field name: (identifier) @property)
(parameter name: (identifier) @variable.parameter)
((identifier) @type (#match? @type "^[A-Z]"))
["const" "var" "fn" "pub" "return" "if" "else" "while" "for" "switch" "break" "continue" "defer" "errdefer" "try" "catch" "orelse" "and" "or" "struct" "enum" "union" "error" "comptime" "inline" "export" "extern" "test" "async" "await" "suspend" "resume" "threadlocal" "packed" "usingnamespace"] @keyword
(boolean) @constant.builtin
[(integer) (float)] @number
[(string) (multiline_string) (character)] @string
(comment) @comment
`;var lang=(name,extensions,line,block)=>import_language.LanguageDescription.of({name,extensions,load:async()=>new import_language.LanguageSupport(import_language.StreamLanguage.define({name:name.toLowerCase(),token:s=>(s.eatWhile(/[\w$]/)||s.next(),null),languageData:{commentTokens:{line,...block?{block}:{}},closeBrackets:{brackets:["(","[","{",'"',"'"]}}}))});function activate(ctx){let g=(name,query)=>({name,query,wasm:()=>ctx.asset(`${name}.wasm`)});ctx.contribute({languages:[lang("Zig",["zig","zon"],"//"),lang("Elixir",["ex","exs"],"#"),lang("Solidity",["sol"],"//",{open:"/*",close:"*/"})],grammars:{Dart:g("dart",dart_default),Elixir:g("elixir",elixir_default),Zig:g("zig",zig_default),Solidity:g("solidity",solidity_default),OCaml:g("ocaml",ocaml_default),"Objective-C":g("objc",objc_default),"Objective-C++":g("objc",objc_default)}})}export{activate};
