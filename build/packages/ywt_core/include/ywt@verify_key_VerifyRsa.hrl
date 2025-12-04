-record(verify_rsa, {
    id :: gleam@option:option(binary()),
    digest_type :: ywt@internal@core:digest_type(),
    exponent :: bigi:big_int(),
    modulus :: bigi:big_int(),
    padding :: ywt@internal@core:padding()
}).
