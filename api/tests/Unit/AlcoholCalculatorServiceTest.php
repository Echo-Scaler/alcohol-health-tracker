<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\Services\AlcoholCalculatorService;
use InvalidArgumentException;
use Tests\TestCase;

class AlcoholCalculatorServiceTest extends TestCase
{
    private AlcoholCalculatorService $calculator;

    protected function setUp(): void
    {
        parent::setUp();
        $this->calculator = new AlcoholCalculatorService();
    }

    public function test_calculates_pure_alcohol_grams_for_beer(): void
    {
        // 350 * 5 / 100 * 0.789 = 13.8075 -> 13.81
        $this->assertSame(13.81, $this->calculator->calculatePureAlcoholGrams(350, 5.0));
    }

    public function test_calculates_pure_alcohol_grams_for_wine(): void
    {
        // 150 * 12 / 100 * 0.789 = 14.202 -> 14.20
        $this->assertSame(14.2, $this->calculator->calculatePureAlcoholGrams(150, 12.0));
    }

    public function test_returns_zero_for_non_alcoholic_drink(): void
    {
        $this->assertSame(0.0, $this->calculator->calculatePureAlcoholGrams(500, 0.0));
    }

    public function test_calculates_who_standard_drinks_using_default_ten_grams(): void
    {
        $this->assertSame(10.0, config('health.standard_drink_grams'));
        $this->assertSame(1.38, $this->calculator->calculateStandardDrinks(13.81));
    }

    public function test_supports_custom_standard_drink_override(): void
    {
        $this->assertSame(1.0, $this->calculator->calculateStandardDrinks(14.0, 14.0));
    }

    public function test_rejects_negative_volume(): void
    {
        $this->expectException(InvalidArgumentException::class);
        $this->calculator->calculatePureAlcoholGrams(-1, 5.0);
    }

    public function test_rejects_abv_above_one_hundred(): void
    {
        $this->expectException(InvalidArgumentException::class);
        $this->calculator->calculatePureAlcoholGrams(100, 101.0);
    }

    public function test_calculates_pure_alcohol_with_quantity_multiplier(): void
    {
        // 350ml * 2 bottles * 5% * 0.789 = 27.615 -> 27.62g
        $this->assertSame(27.62, $this->calculator->calculatePureAlcoholGrams(350, 5.0, 2));
    }

    public function test_rejects_quantity_below_one(): void
    {
        $this->expectException(InvalidArgumentException::class);
        $this->calculator->calculatePureAlcoholGrams(350, 5.0, 0);
    }
}
