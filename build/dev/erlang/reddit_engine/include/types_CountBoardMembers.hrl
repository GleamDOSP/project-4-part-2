-record(count_board_members, {
    subreddit_id :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, integer()} | {error, binary()})
}).
