-record(unsubscribe_from_board, {
    username :: binary(),
    subreddit_name :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, binary()} | {error, binary()})
}).
