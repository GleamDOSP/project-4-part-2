-record(comment, {
    id :: types:uuid(),
    content :: binary(),
    parent_id :: gleam@option:option(types:uuid()),
    author :: binary(),
    timestamp :: gleam@time@timestamp:timestamp(),
    upvote :: integer(),
    downvote :: integer()
}).
