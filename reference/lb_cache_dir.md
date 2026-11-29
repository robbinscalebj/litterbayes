# Where compiled models are cached

With the rstan backend, each model structure (form, family, error model
and prior distributions) is compiled once and saved here; later fits
reuse it. `lb_cache_clear()` deletes the saved models, e.g. after
updating brms or rstan.

## Usage

``` r
lb_cache_dir()

lb_cache_clear()
```

## Value

`lb_cache_dir()`: the cache folder's path. `lb_cache_clear()`: the
deleted files, invisibly.

## See also

Other fitting:
[`check_lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/check_lb_fit.md),
[`lb_check_data()`](https://robbinscalebj.github.io/litterbayes/reference/lb_check_data.md),
[`lb_fit()`](https://robbinscalebj.github.io/litterbayes/reference/lb_fit.md),
[`parameter_posteriors()`](https://robbinscalebj.github.io/litterbayes/reference/parameter_posteriors.md)
