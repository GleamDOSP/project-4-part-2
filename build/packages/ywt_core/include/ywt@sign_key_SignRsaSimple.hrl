-record(sign_rsa_simple, {
    id :: gleam@option:option(binary()),
    digest_type :: ywt@internal@core:digest_type(),
    public_exponent :: bigi:big_int(),
    modulus :: bigi:big_int(),
    private_exponent :: bigi:big_int(),
    padding :: ywt@internal@core:padding()
}).
