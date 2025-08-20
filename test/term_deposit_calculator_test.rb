# frozen_string_literal: true

require 'test_helper'

class TermDepositCalculatorTest < Minitest::Test
  def test_initialize_creates_valid_calculator_with_proper_inputs
    calculator = TermDepositCalculator.new(10_000, 1.10, 3, 'annually')

    assert_equal 10_000.0, calculator.principal
    assert_equal 1.10, calculator.interest_rate
    assert_equal 3.0, calculator.term_years
    assert_equal 'annually', calculator.frequency
  end

  def test_calculate_final_balance_with_payment_at_maturity
    calculator = TermDepositCalculator.new(10_000, 1.10, 3, 'at_maturity')
    final_balance = calculator.calculate_final_balance

    assert_equal 10_330, final_balance
  end

  def test_calculate_final_balance_with_payment_at_maturity_different_inputs
    calculator = TermDepositCalculator.new(5000, 2.5, 2, 'at_maturity')
    final_balance = calculator.calculate_final_balance

    assert_equal 5250, final_balance
  end

  def test_calculate_final_balance_with_annual_compounding
    calculator = TermDepositCalculator.new(10_000, 5.0, 2, 'annually')
    final_balance = calculator.calculate_final_balance

    assert_equal 11_025, final_balance
  end

  def test_calculate_final_balance_with_quarterly_compounding
    calculator = TermDepositCalculator.new(1000, 4.0, 1, 'quarterly')
    final_balance = calculator.calculate_final_balance

    assert_equal 1040.6, final_balance
  end

  def test_calculate_final_balance_with_monthly_compounding
    calculator = TermDepositCalculator.new(2000, 6.0, 1, 'monthly')
    final_balance = calculator.calculate_final_balance

    assert_equal 2123.36, final_balance
  end

  def test_handles_zero_interest_rate
    calculator = TermDepositCalculator.new(10_000, 0, 3, 'annually')
    final_balance = calculator.calculate_final_balance

    assert_equal 10_000, final_balance
  end

  def test_handles_fractional_years
    calculator = TermDepositCalculator.new(10_000, 5.0, 0.5, 'annually')
    final_balance = calculator.calculate_final_balance

    assert_equal 10_246.95, final_balance
  end
end
