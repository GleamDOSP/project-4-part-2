-record(subscribe_to_board, {
    username :: binary(),
    subreddit_name :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, binary()} | {error, binary()})
}).
