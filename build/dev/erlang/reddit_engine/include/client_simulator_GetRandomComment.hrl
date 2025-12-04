-record(get_random_comment, {
    respond_to :: gleam@erlang@process:subject({ok,
            {binary(), binary(), binary()}} |
        {error, nil})
}).
