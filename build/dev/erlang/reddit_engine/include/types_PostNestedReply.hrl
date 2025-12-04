-record(post_nested_reply, {
    username :: binary(),
    subreddit_id :: binary(),
    post_id :: types:uuid(),
    parent_comment_id :: types:uuid(),
    content :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, types:uuid()} |
        {error, binary()})
}).
