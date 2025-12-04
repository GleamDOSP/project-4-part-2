-record(post, {
    id :: types:uuid(),
    title :: binary(),
    content :: binary(),
    author :: binary(),
    comments :: gleam@dict:dict(types:uuid(), types:reply()),
    upvote :: integer(),
    downvote :: integer(),
    timestamp :: gleam@time@timestamp:timestamp()
}).
