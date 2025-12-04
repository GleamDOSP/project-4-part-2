-record(transmit_message, {
    from_username :: binary(),
    to_username :: binary(),
    content :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, binary()} | {error, binary()})
}).
