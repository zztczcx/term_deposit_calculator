# frozen_string_literal: true

require 'test_helper'

class CLICommandsCalculateTest < Minitest::Test
  def setup
    @command = CLI::Commands::Calculate.new
  end

  def test_validates_principal_amount_negative
    assert_output("Error: principal must be a positive number\nRun 'term_deposit_calc.rb calculate --help' for usage information.\n") do
      assert_raises(SystemExit) do
        @command.call(principal: -1000.0, rate: 1.0, term: 1, frequency: 'monthly')
      end
    end
  end

  def test_validates_principal_amount_zero
    assert_output("Error: principal must be a positive number\nRun 'term_deposit_calc.rb calculate --help' for usage information.\n") do
      assert_raises(SystemExit) do
        @command.call(principal: 0.0, rate: 1.0, term: 1, frequency: 'monthly')
      end
    end
  end

  def test_validates_interest_rate
    assert_output("Error: rate must be a non-negative number\nRun 'term_deposit_calc.rb calculate --help' for usage information.\n") do
      assert_raises(SystemExit) do
        @command.call(principal: 10_000.0, rate: -1.0, term: 3.0, frequency: 'annually')
      end
    end
  end

  def test_validates_term_zero
    assert_output("Error: term must be a positive number\nRun 'term_deposit_calc.rb calculate --help' for usage information.\n") do
      assert_raises(SystemExit) do
        @command.call(principal: 10_000.0, rate: 1.10, term: 0.0, frequency: 'annually')
      end
    end
  end

  def test_validates_term_negative
    assert_output("Error: term must be a positive number\nRun 'term_deposit_calc.rb calculate --help' for usage information.\n") do
      assert_raises(SystemExit) do
        @command.call(principal: 10_000.0, rate: 1.10, term: -1.0, frequency: 'annually')
      end
    end
  end

  def test_validates_payment_frequency
    assert_output("Error: frequency must be one of: monthly, quarterly, annually, at_maturity\nRun 'term_deposit_calc.rb calculate --help' for usage information.\n") do
      assert_raises(SystemExit) do
        @command.call(principal: 10_000.0, rate: 1.10, term: 3.0, frequency: 'invalid')
      end
    end
  end

  def test_prints_correct_final_balance_for_payment_at_maturity
    assert_output("The Final balance is: $10330.00.\n") do
      @command.call(principal: 10_000.0, rate: 1.10, term: 3, frequency: 'at_maturity')
    end
  end

  def test_prints_correct_final_balance_for_quarterly_compounding
    assert_output("The Final balance is: $5255.54.\n") do
      @command.call(principal: 5000.0, rate: 2.5, term: 2, frequency: 'quarterly')
    end
  end

  def test_prints_correct_final_balance_for_monthly_compounding
    assert_output("The Final balance is: $2123.36.\n") do
      @command.call(principal: 2000.0, rate: 6.0, term: 1, frequency: 'monthly')
    end
  end
end
