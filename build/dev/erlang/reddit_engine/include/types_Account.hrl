-record(account, {
    username :: binary(),
    upv :: integer(),
    down :: integer(),
    subscribed_subreddits :: gleam@set:set(binary()),
    messages :: list(types:direct_message())
}).
