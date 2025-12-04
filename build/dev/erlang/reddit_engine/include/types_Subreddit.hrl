-record(subreddit, {
    name :: binary(),
    description :: binary(),
    subscribers :: gleam@set:set(binary()),
    posts :: list(types:submission())
}).
