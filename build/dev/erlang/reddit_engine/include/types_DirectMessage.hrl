-record(direct_message, {
    from :: binary(),
    to :: binary(),
    content :: binary(),
    timestamp :: gleam@time@timestamp:timestamp()
}).
