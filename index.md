# litterbayes

*This package is currently in development! If you would like to test or
contribute, please message Caleb and/or generate an
[Issue](https://github.com/robbinscalebj/litterbayes/issues).*

Litterbayes allows users to fit Bayesian models of litter mass loss that
enable proper uncertainty propagation to model-derived quantities.
Default priors on parameters are weakly informed by the breadth of
litter decomposition research.

This package was inspired by and intended to build on the wonderful
[{litterfitter} package](https://traitecoevo.github.io/litterfitter/),
which takes an maximum likelihood optimization approach to model
fitting.

## Installation

You can install the development version of litterbayes from
[GitHub](https://github.com/) with:

``` r

# install.packages("pak")
pak::pak("robbinscalebj/litterbayes")
```

## Example

Working on a more complete set of examples!

``` r

library(litterbayes)
library(dplyr)
library(tidyr)
library(ggplot2)
## basic example code
```

Litterbayes enables the estimation of non-linear models of litter
decomposition. Exploring these different models/functional forms is
easiest via
[`lb_predict_form()`](https://robbinscalebj.github.io/litterbayes/reference/lb_predict_form.md),
which take a model form and specifications of its parameters as
arguments

``` r

weib_pred <- expand_grid(days = seq(from = 0, to = 120, by = 2), alpha = c(0.5,2), beta = c(50,120))|>
  mutate(mass = lb_predict_form("weibull", days = days, alpha = alpha, beta = beta,m0 = 5))|>
  mutate(across(c(alpha, beta), as.factor))

pow_pred <- expand_grid(days = seq(from = 0, to = 120, by = 2), r = c(0.05,0.25), alpha = c(0.5,1,2), beta = c(150))|>
  mutate(mass = lb_predict_form("pow", days = days, k1 = 0.6, r = r, alpha = alpha, beta = beta,m0 = 5))|>
  mutate(across(c(alpha, beta, r), as.factor))
  
```

``` r

ggplot(weib_pred, aes(y = mass, x = days, color = alpha, linetype = beta))+
  geom_line()+
  theme_bw()
```

![plot of chunk weibull
example](reference/figures/README-weibull%20example-1.png)

plot of chunk weibull example

``` r


ggplot(pow_pred, aes(y = mass, x = days, color = alpha, linetype = r))+
  geom_line()+
  theme_bw()
```

![plot of chunk weibull
example](reference/figures/README-weibull%20example-2.png)

plot of chunk weibull example

## Generating prior predictions

## Fitting models to data
