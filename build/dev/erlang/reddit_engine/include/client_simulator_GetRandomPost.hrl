-record(get_random_post, {
    respond_to :: gleam@erlang@process:subject({ok, {binary(), binary()}} |
        {error, nil})
}).
