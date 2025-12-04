-record(publish_submission, {
    username :: binary(),
    subreddit_id :: binary(),
    content :: binary(),
    title :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, types:uuid()} |
        {error, binary()})
}).
