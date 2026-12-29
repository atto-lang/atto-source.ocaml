(* attoc-ocaml: fail-closed scaffold. Prints its version; refuses every compilation request. *)
let version = "0.0.0-scaffold"

let () =
  match Array.to_list Sys.argv with
  | [ _; "--version" ] -> print_endline ("attoc-ocaml " ^ version)
  | _ ->
      prerr_endline "ATTO-E-CAPABILITY-UNSUPPORTED: attoc-ocaml is a scaffold; no Atto frontend or backend is implemented yet";
      exit 2
