(* Hosted profile only. The checker validates digest and plan before emission. *)
external checked_plan : string array -> string = "session_plan"

let () =
  let plan = checked_plan Sys.argv in
  if plan = "" then (prerr_endline "ATTO-E-BACKEND-SESSION"; exit 1);
  Printf.printf {|data $pkg = { b "archive_store", b 0 }
data $sym = { b "session_blocking", b 0 }
data $digest = { b "%s", b 0 }
data $plan = { b "%s", b 0 }
export function w $main(w %%argc, l %%argv) {
@start
    %%rc =w call $atto_native_launch_session(w %%argc, l %%argv, l $pkg, l $sym, l $digest, l $plan)
    ret %%rc
}
%!|} Sys.argv.(5) plan
