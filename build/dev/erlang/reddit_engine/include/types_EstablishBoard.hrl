-record(establish_board, {
    username :: binary(),
    name :: binary(),
    description :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, binary()} | {error, binary()})
}).
