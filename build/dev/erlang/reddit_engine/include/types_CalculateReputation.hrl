-record(calculate_reputation, {
    sender_username :: binary(),
    username :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, integer()} | {error, binary()})
}).
