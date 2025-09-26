---
title: How Trustworthy is Rspec ?
sub_title: How I Fell into a pitfall? ~How I Failed the code interview~
author: Chenxu(Joe) Zhao
location: Ferocia, Melbourne CBD
date: 25/Sep/2025
theme: 
    #name: tokyonight-storm 
    path: /Users/chzhao/.config/presenterm/themes/jojo.yaml
---

About Me
===

<!-- column_layout: [3, 2] -->

<!-- column: 0 -->
## Senior Software Engineer at SEEK

### Ruby, Elixir, Python, Golang, K8S

#### Linkedin: https://www.linkedin.com/in/chenxu-joe-zhao/

<!-- column: 1 -->

![](qr.png)

<!-- reset_layout -->

Other things I like to do:

* penetration testing: hack-the-box
* music: jazz, techno 
* cook and drink beer: 🍺 🍺 🍺


<!-- end_slide -->

The Agenda
===

* The screwed up story

* How to replicate the failure

* Why it is a pitfall of rspec

* How to prevent it

<!-- end_slide -->

What is our daily dev cycle? 
===

<!-- pause -->

<!-- column_layout: [1, 3, 1] -->
<!-- column: 0 -->
<!-- column: 1 -->
make changes --> run test --> push the commits --> waiting for the CI to finish ☕
<!-- column: 2 -->
<!-- reset_layout -->

<!-- pause -->

When we cycle locally? 
---

<!-- pause -->

<!-- column_layout: [1, 3, 1] -->
<!-- column: 0 -->
<!-- column: 1 -->
make changes --> run test
<!-- column: 2 -->
<!-- reset_layout -->

<!-- pause -->

<!-- column_layout: [1, 3, 1] -->
<!-- column: 0 -->
<!-- column: 1 -->
So I did one change based on **Rubocop**'s suggestion 
<!-- column: 2 -->
<!-- reset_layout -->


```ruby {1-5,7-10|all}
./lib/interest_strategy/compound_interest.rb

module InterestStrategy
  class CompoundInterest < Base
    def initialize(frequency)   # Call `super` to initialize the state of the parent class
      super
      @frequency = frequency
    end
  end
end
```

<!-- end_slide -->


```shell
⇒  rspec
.....

Finished in 0.01736 seconds (files took 0.27687 seconds to load)
6 examples, 0 failures

```
<!-- pause -->

**Would you trust that RSpec run all the tests and didn't find any failures?**
===

<!-- pause -->

# Me: 
> Yes

<!-- pause -->
# Interviewer:
> Unfortunately there were quite a few errors in your code, namely around compound interest.
> The run example you've given errors and unfortunately so does the test suite. 

<!-- end_slide -->

What if I run the specific test for the file that changed in the last second?
---

```shell
⇒  rspec spec/term_deposit_calculator_spec.rb

Finished in 0.00455 seconds (files took 0.26099 seconds to load)
8 examples, 6 failures

Failed examples:

rspec ./spec/term_deposit_calculator_spec.rb:7 # TermDepositCalculator#initialize creates a valid calculator with proper inputs
rspec ./spec/term_deposit_calculator_spec.rb:35 # TermDepositCalculator#calculate_final_balance with compound interest calculates correctly for annual compounding
rspec ./spec/term_deposit_calculator_spec.rb:42 # TermDepositCalculator#calculate_final_balance with compound interest calculates correctly for quarterly compounding
rspec ./spec/term_deposit_calculator_spec.rb:49 # TermDepositCalculator#calculate_final_balance with compound interest calculates correctly for monthly compounding
rspec ./spec/term_deposit_calculator_spec.rb:58 # TermDepositCalculator#calculate_final_balance edge cases handles zero interest rate
rspec ./spec/term_deposit_calculator_spec.rb:65 # TermDepositCalculator#calculate_final_balance edge cases handles fractional years

```

<!-- speaker_note: did rspec not the test??? -->

<!-- end_slide -->

Is there any way to force RSpec to run all the rspecs ???
===

<!-- pause -->

I didn't find any options , but we can set RSpec to run randomly
---

<!-- pause -->

```ruby

RSpec.configure do |config|
  config.order = :random
end

```
<!-- pause -->

```shell
⇒  rspec

Finished in 0.00455 seconds (files took 0.26099 seconds to load)
5 examples, 0 failures

```


<!-- pause -->

```shell
⇒  rspec

Finished in 0.00455 seconds (files took 0.26099 seconds to load)
14 examples, 6 failures

Failed examples:                                                                                                                                                                                           
rspec ./spec/term_deposit_calculator_spec.rb:65 # TermDepositCalculator#calculate_final_balance edge cases handles fractional years                                                                        
rspec ./spec/term_deposit_calculator_spec.rb:58 # TermDepositCalculator#calculate_final_balance edge cases handles zero interest rate

.....
```

<!-- pause -->

```shell
⇒  rspec

Finished in 0.00455 seconds (files took 0.26099 seconds to load)
1 examples, 0 failures

```
<!-- pause -->

![image:width:50%](shock.png)


<!-- end_slide -->


Why is it so inconsistent ? Why doesn't rspec run all the examples?
===

<!-- pause -->

# google: rspec didn't run all tests 

> rspec-core#2246: Unhandled SystemExit causes later specs to silently not run

> rspec-core#2413: If the code under test calls exit, failures become passes (overall)

<!-- pause -->


I realised I called `exit 1` in the `call` method
---

```ruby

      def call(**options)
        validated_inputs = validate_inputs(**options)
        calculator = TermDepositCalculator.new(
          validated_inputs[:principal],
          validated_inputs[:rate],
          validated_inputs[:term],
          validated_inputs[:frequency]
        )
        final_balance = calculator.calculate_final_balance

        display_results(final_balance)
      rescue ArgumentError => e
        puts "Argument Error: #{e.message}"
        puts "Run 'term_deposit_calc.rb calculate --help' for usage information."
        exit 1
      end

```

<!-- pause -->

![](rubocop.png)

<!-- end_slide -->

How can we make the failure more explicitly?
====


<!-- pause -->
* always setup order randomly

```ruby

RSpec.configure do |config|
  config.order = :random
end

```
<!-- pause -->
* make the exit code of rspec more obvious 

```bash

rspec      
.....

Finished in 0.01576 seconds (files took 0.33252 seconds to load)
6 examples, 0 failures

chzhao@M3033:term_deposit_calculator ⇒  [1]

```
<!-- pause -->
* setup the CI (Github Actions) 

![image:width:70%](ci.png)

<!-- end_slide -->

Acknowledgements
====

> Presenterm https://github.com/mfontanini/presenterm

> Chatgpt 
