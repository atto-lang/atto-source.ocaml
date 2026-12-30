// The compiler borrows argv only during the synchronous check. No OCaml
// allocation occurs until the checker has returned and released all pointers.
#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>
#include <string.h>
extern int atto_check_session_v1(int, const char *const *, char *, size_t);

CAMLprim value session_plan(value args) {
    CAMLparam1(args);
    char plan[196];
    const char *argv[7];
    if (Wosize_val(args) != 7) CAMLreturn(caml_copy_string(""));
    for (int i = 0; i < 7; ++i) {
        argv[i] = String_val(Field(args, i));
        if (strlen(argv[i]) != caml_string_length(Field(args, i)))
            CAMLreturn(caml_copy_string(""));
    }
    if (atto_check_session_v1(7, argv, plan, sizeof plan))
        CAMLreturn(caml_copy_string(""));
    CAMLreturn(caml_copy_string(plan));
}
