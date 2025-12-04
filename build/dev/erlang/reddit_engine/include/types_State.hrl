-record(state, {
    subject :: gleam@erlang@process:subject(types:command()),
    accounts :: gleam@dict:dict(binary(), types:account()),
    subreddits :: gleam@dict:dict(binary(), types:subreddit())
}).
