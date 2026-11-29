# Priors for initial mass and handling error from handling bags

Summarizes a batch's handling bags into `m0` and `tau` prior rows, so
series that share the batch can use them without carrying the bags as
data. With \\n\\ bags whose mass after handling, as a fraction of their
starting mass, has mean \\\bar{m}\\ and standard deviation \\s\\:
\$\$m_0 \sim \mathrm{Normal}(\bar{m},\\ s/\sqrt{n})\$\$ \$\$\tau \sim
\mathrm{Lognormal}(\ln(s/\bar{m}),\\ 1/\sqrt{2(n - 1)})\$\$ where
\\1/\sqrt{2(n-1)}\\ is the approximate standard error of a log standard
deviation.

## Usage

``` r
lb_handling_priors(mass, initial_mass)
```

## Arguments

- mass:

  Mass of each handling bag after the trip.

- initial_mass:

  Their starting masses, in the same unit; 1 when `mass` is already a
  proportion of starting mass.

## Value

Prior rows for `m0` and `tau`, to replace the defaults with
[`dplyr::rows_update()`](https://dplyr.tidyverse.org/reference/rows.html).

## See also

Other priors:
[`lb_default_priors()`](https://robbinscalebj.github.io/litterbayes/reference/lb_default_priors.md),
[`lb_prior_draws()`](https://robbinscalebj.github.io/litterbayes/reference/lb_prior_draws.md),
[`lb_simulate()`](https://robbinscalebj.github.io/litterbayes/reference/lb_simulate.md)

## Examples

``` r
before <- c(3.02, 2.95, 3.10, 2.98, 3.05, 3.01, 2.97, 3.04, 2.99, 3.00)
after <- c(2.93, 2.92, 2.98, 2.90, 2.97, 2.91, 2.92, 2.95, 2.90, 2.93)
lb_default_priors("pow") |>
  dplyr::rows_update(lb_handling_priors(after, before), by = "par")
#> # A tibble: 8 × 5
#>   form  set   par   prior                     note                              
#>   <chr> <chr> <chr> <chr>                     <chr>                             
#> 1 pow   weak  r     beta(1.5, 8)              leachable share > 0.5 very unlike…
#> 2 pow   weak  k1    lognormal(-1, 0.5)        median 0.37/d; working value      
#> 3 pow   weak  alpha gamma(1, 0.2)             working value                     
#> 4 pow   weak  beta  lognormal(5, 1.5)         median 148 d; working value       
#> 5 all   all   sigma normal(0, 0.1)            residual SD, fraction of starting…
#> 6 all   all   m0    normal(0.9735, 0.002578)  from 10 handling bags             
#> 7 all   all   tau   lognormal(-4.783, 0.2357) from 10 handling bags             
#> 8 all   all   sf    normal(0, 0.1)            field residual SD after day 0, sp…
```
