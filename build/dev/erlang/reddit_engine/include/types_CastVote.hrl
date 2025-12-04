-record(cast_vote, {
    subreddit_id :: binary(),
    username :: binary(),
    post_id :: types:uuid(),
    vote :: types:vote_type(),
    reply_to :: gleam@erlang@process:subject({ok, binary()} | {error, binary()})
}).
