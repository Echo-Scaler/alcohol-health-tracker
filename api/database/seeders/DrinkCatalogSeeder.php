<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Models\DrinkCatalogItem;
use Illuminate\Database\Seeder;

class DrinkCatalogSeeder extends Seeder
{
    /**
     * Curated built-in drink database across Beer, Wine, Whisky, Sake, Shochu & Cocktail.
     * Uses deterministic UUIDs so seeding is idempotent across environments.
     */
    public function run(): void
    {
        $items = [
            // --- Beer ---
            [
                'id' => '00000000-0000-4000-8000-000000000101',
                'name' => 'Asahi Super Dry',
                'brand' => 'Asahi',
                'category' => 'beer',
                'default_volume_ml' => 350,
                'default_unit_label' => 'can',
                'abv_percent' => 5.0,
                'barcode' => '4901004006714',
                'serving_presets_json' => [
                    ['label' => '350 ml Can', 'volume_ml' => 350, 'unit_label' => 'can'],
                    ['label' => '500 ml Can', 'volume_ml' => 500, 'unit_label' => 'can'],
                    ['label' => '633 ml Bottle', 'volume_ml' => 633, 'unit_label' => 'bottle'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000102',
                'name' => 'Kirin Ichiban',
                'brand' => 'Kirin',
                'category' => 'beer',
                'default_volume_ml' => 350,
                'default_unit_label' => 'can',
                'abv_percent' => 5.0,
                'barcode' => '4901411175119',
                'serving_presets_json' => [
                    ['label' => '350 ml Can', 'volume_ml' => 350, 'unit_label' => 'can'],
                    ['label' => '500 ml Can', 'volume_ml' => 500, 'unit_label' => 'can'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000103',
                'name' => 'Sapporo Black Label',
                'brand' => 'Sapporo',
                'category' => 'beer',
                'default_volume_ml' => 350,
                'default_unit_label' => 'can',
                'abv_percent' => 5.0,
                'barcode' => '4901880851507',
                'serving_presets_json' => [
                    ['label' => '350 ml Can', 'volume_ml' => 350, 'unit_label' => 'can'],
                    ['label' => '500 ml Can', 'volume_ml' => 500, 'unit_label' => 'can'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000104',
                'name' => 'Heineken Lager',
                'brand' => 'Heineken',
                'category' => 'beer',
                'default_volume_ml' => 330,
                'default_unit_label' => 'bottle',
                'abv_percent' => 5.0,
                'barcode' => '8712000025649',
                'serving_presets_json' => [
                    ['label' => '330 ml Bottle', 'volume_ml' => 330, 'unit_label' => 'bottle'],
                    ['label' => '500 ml Can', 'volume_ml' => 500, 'unit_label' => 'can'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000105',
                'name' => 'Guinness Draught',
                'brand' => 'Guinness',
                'category' => 'beer',
                'default_volume_ml' => 440,
                'default_unit_label' => 'can',
                'abv_percent' => 4.2,
                'barcode' => '5000213022269',
                'serving_presets_json' => [
                    ['label' => '330 ml Can', 'volume_ml' => 330, 'unit_label' => 'can'],
                    ['label' => '440 ml Can', 'volume_ml' => 440, 'unit_label' => 'can'],
                    ['label' => '568 ml Pint', 'volume_ml' => 568, 'unit_label' => 'glass'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000106',
                'name' => 'Craft IPA',
                'brand' => 'House Craft',
                'category' => 'beer',
                'default_volume_ml' => 355,
                'default_unit_label' => 'can',
                'abv_percent' => 6.5,
                'barcode' => '4900000001066',
                'serving_presets_json' => [
                    ['label' => '355 ml Can', 'volume_ml' => 355, 'unit_label' => 'can'],
                    ['label' => '473 ml Pint', 'volume_ml' => 473, 'unit_label' => 'glass'],
                ],
            ],

            // --- Wine ---
            [
                'id' => '00000000-0000-4000-8000-000000000201',
                'name' => 'Cabernet Sauvignon',
                'brand' => 'Red Wine',
                'category' => 'wine',
                'default_volume_ml' => 150,
                'default_unit_label' => 'glass',
                'abv_percent' => 13.5,
                'barcode' => '3263280102014',
                'serving_presets_json' => [
                    ['label' => '125 ml Small', 'volume_ml' => 125, 'unit_label' => 'glass'],
                    ['label' => '150 ml Standard', 'volume_ml' => 150, 'unit_label' => 'glass'],
                    ['label' => '750 ml Bottle', 'volume_ml' => 750, 'unit_label' => 'bottle'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000202',
                'name' => 'Chardonnay',
                'brand' => 'White Wine',
                'category' => 'wine',
                'default_volume_ml' => 150,
                'default_unit_label' => 'glass',
                'abv_percent' => 12.5,
                'barcode' => '3263280102021',
                'serving_presets_json' => [
                    ['label' => '125 ml Small', 'volume_ml' => 125, 'unit_label' => 'glass'],
                    ['label' => '150 ml Standard', 'volume_ml' => 150, 'unit_label' => 'glass'],
                    ['label' => '750 ml Bottle', 'volume_ml' => 750, 'unit_label' => 'bottle'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000203',
                'name' => 'Prosecco Brut',
                'brand' => 'Sparkling Wine',
                'category' => 'wine',
                'default_volume_ml' => 125,
                'default_unit_label' => 'glass',
                'abv_percent' => 11.0,
                'barcode' => '8000123002035',
                'serving_presets_json' => [
                    ['label' => '125 ml Flute', 'volume_ml' => 125, 'unit_label' => 'glass'],
                    ['label' => '150 ml Glass', 'volume_ml' => 150, 'unit_label' => 'glass'],
                    ['label' => '750 ml Bottle', 'volume_ml' => 750, 'unit_label' => 'bottle'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000204',
                'name' => 'Pinot Noir',
                'brand' => 'Red Wine',
                'category' => 'wine',
                'default_volume_ml' => 150,
                'default_unit_label' => 'glass',
                'abv_percent' => 13.0,
                'barcode' => '3263280102045',
                'serving_presets_json' => [
                    ['label' => '150 ml Glass', 'volume_ml' => 150, 'unit_label' => 'glass'],
                    ['label' => '750 ml Bottle', 'volume_ml' => 750, 'unit_label' => 'bottle'],
                ],
            ],

            // --- Whisky ---
            [
                'id' => '00000000-0000-4000-8000-000000000301',
                'name' => 'Suntory Kakubin',
                'brand' => 'Suntory',
                'category' => 'whisky',
                'default_volume_ml' => 45,
                'default_unit_label' => 'shot',
                'abv_percent' => 40.0,
                'barcode' => '4901777284289',
                'serving_presets_json' => [
                    ['label' => '30 ml Single', 'volume_ml' => 30, 'unit_label' => 'shot'],
                    ['label' => '45 ml Jigger', 'volume_ml' => 45, 'unit_label' => 'shot'],
                    ['label' => '60 ml Double', 'volume_ml' => 60, 'unit_label' => 'shot'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000302',
                'name' => 'Yamazaki Single Malt',
                'brand' => 'Suntory',
                'category' => 'whisky',
                'default_volume_ml' => 45,
                'default_unit_label' => 'shot',
                'abv_percent' => 43.0,
                'barcode' => '4901777233812',
                'serving_presets_json' => [
                    ['label' => '30 ml Single', 'volume_ml' => 30, 'unit_label' => 'shot'],
                    ['label' => '45 ml Jigger', 'volume_ml' => 45, 'unit_label' => 'shot'],
                    ['label' => '60 ml Double', 'volume_ml' => 60, 'unit_label' => 'shot'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000303',
                'name' => 'Johnnie Walker Black Label',
                'brand' => 'Johnnie Walker',
                'category' => 'whisky',
                'default_volume_ml' => 45,
                'default_unit_label' => 'shot',
                'abv_percent' => 40.0,
                'barcode' => '5000267023601',
                'serving_presets_json' => [
                    ['label' => '30 ml Single', 'volume_ml' => 30, 'unit_label' => 'shot'],
                    ['label' => '45 ml Jigger', 'volume_ml' => 45, 'unit_label' => 'shot'],
                    ['label' => '60 ml Double', 'volume_ml' => 60, 'unit_label' => 'shot'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000304',
                'name' => 'Maker\'s Mark Bourbon',
                'brand' => 'Maker\'s Mark',
                'category' => 'whisky',
                'default_volume_ml' => 45,
                'default_unit_label' => 'shot',
                'abv_percent' => 45.0,
                'barcode' => '0085246139431',
                'serving_presets_json' => [
                    ['label' => '30 ml Single', 'volume_ml' => 30, 'unit_label' => 'shot'],
                    ['label' => '45 ml Jigger', 'volume_ml' => 45, 'unit_label' => 'shot'],
                    ['label' => '60 ml Double', 'volume_ml' => 60, 'unit_label' => 'shot'],
                ],
            ],

            // --- Sake ---
            [
                'id' => '00000000-0000-4000-8000-000000000401',
                'name' => 'Dassai 45 Junmai Daiginjo',
                'brand' => 'Dassai',
                'category' => 'sake',
                'default_volume_ml' => 180,
                'default_unit_label' => 'cup',
                'abv_percent' => 16.0,
                'barcode' => '4936446001501',
                'serving_presets_json' => [
                    ['label' => '90 ml Half Go', 'volume_ml' => 90, 'unit_label' => 'cup'],
                    ['label' => '180 ml 1 Go', 'volume_ml' => 180, 'unit_label' => 'cup'],
                    ['label' => '300 ml Bottle', 'volume_ml' => 300, 'unit_label' => 'bottle'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000402',
                'name' => 'Kubota Senju',
                'brand' => 'Asahi Shuzo',
                'category' => 'sake',
                'default_volume_ml' => 180,
                'default_unit_label' => 'cup',
                'abv_percent' => 15.0,
                'barcode' => '4984283002015',
                'serving_presets_json' => [
                    ['label' => '90 ml Half Go', 'volume_ml' => 90, 'unit_label' => 'cup'],
                    ['label' => '180 ml 1 Go', 'volume_ml' => 180, 'unit_label' => 'cup'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000403',
                'name' => 'Gekkeikan Traditional Sake',
                'brand' => 'Gekkeikan',
                'category' => 'sake',
                'default_volume_ml' => 180,
                'default_unit_label' => 'cup',
                'abv_percent' => 15.6,
                'barcode' => '4901030112205',
                'serving_presets_json' => [
                    ['label' => '180 ml 1 Go', 'volume_ml' => 180, 'unit_label' => 'cup'],
                    ['label' => '360 ml 2 Go', 'volume_ml' => 360, 'unit_label' => 'bottle'],
                ],
            ],

            // --- Shochu ---
            [
                'id' => '00000000-0000-4000-8000-000000000501',
                'name' => 'Kuro Kirishima (Imo Shochu)',
                'brand' => 'Kirishima',
                'category' => 'shochu',
                'default_volume_ml' => 90,
                'default_unit_label' => 'glass',
                'abv_percent' => 25.0,
                'barcode' => '4972776946959',
                'serving_presets_json' => [
                    ['label' => '60 ml On Rocks', 'volume_ml' => 60, 'unit_label' => 'glass'],
                    ['label' => '90 ml Standard', 'volume_ml' => 90, 'unit_label' => 'glass'],
                    ['label' => '120 ml Tall', 'volume_ml' => 120, 'unit_label' => 'glass'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000502',
                'name' => 'Iichiko Silhouette (Mugi)',
                'brand' => 'Iichiko',
                'category' => 'shochu',
                'default_volume_ml' => 90,
                'default_unit_label' => 'glass',
                'abv_percent' => 25.0,
                'barcode' => '4906666111127',
                'serving_presets_json' => [
                    ['label' => '60 ml On Rocks', 'volume_ml' => 60, 'unit_label' => 'glass'],
                    ['label' => '90 ml Standard', 'volume_ml' => 90, 'unit_label' => 'glass'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000503',
                'name' => 'Jinro Chamisul Fresh',
                'brand' => 'Jinro',
                'category' => 'shochu',
                'default_volume_ml' => 50,
                'default_unit_label' => 'shot',
                'abv_percent' => 16.5,
                'barcode' => '8801048101023',
                'serving_presets_json' => [
                    ['label' => '50 ml Shot', 'volume_ml' => 50, 'unit_label' => 'shot'],
                    ['label' => '360 ml Bottle', 'volume_ml' => 360, 'unit_label' => 'bottle'],
                ],
            ],

            // --- Cocktail / RTD ---
            [
                'id' => '00000000-0000-4000-8000-000000000601',
                'name' => 'Kaku Highball Can',
                'brand' => 'Suntory',
                'category' => 'cocktail',
                'default_volume_ml' => 350,
                'default_unit_label' => 'can',
                'abv_percent' => 7.0,
                'barcode' => '4901777201439',
                'serving_presets_json' => [
                    ['label' => '350 ml Can', 'volume_ml' => 350, 'unit_label' => 'can'],
                    ['label' => '500 ml Can', 'volume_ml' => 500, 'unit_label' => 'can'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000602',
                'name' => 'Kodawari Lemon Sour',
                'brand' => 'Suntory',
                'category' => 'cocktail',
                'default_volume_ml' => 350,
                'default_unit_label' => 'can',
                'abv_percent' => 7.0,
                'barcode' => '4901777332508',
                'serving_presets_json' => [
                    ['label' => '350 ml Can', 'volume_ml' => 350, 'unit_label' => 'can'],
                    ['label' => '500 ml Can', 'volume_ml' => 500, 'unit_label' => 'can'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000603',
                'name' => 'Gin & Tonic',
                'brand' => 'Classic Cocktail',
                'category' => 'cocktail',
                'default_volume_ml' => 250,
                'default_unit_label' => 'glass',
                'abv_percent' => 9.0,
                'barcode' => '4900000006030',
                'serving_presets_json' => [
                    ['label' => '250 ml Glass', 'volume_ml' => 250, 'unit_label' => 'glass'],
                    ['label' => '350 ml Tall', 'volume_ml' => 350, 'unit_label' => 'glass'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000604',
                'name' => 'Mojito',
                'brand' => 'Classic Cocktail',
                'category' => 'cocktail',
                'default_volume_ml' => 250,
                'default_unit_label' => 'glass',
                'abv_percent' => 10.0,
                'barcode' => '4900000006047',
                'serving_presets_json' => [
                    ['label' => '250 ml Glass', 'volume_ml' => 250, 'unit_label' => 'glass'],
                ],
            ],
            [
                'id' => '00000000-0000-4000-8000-000000000605',
                'name' => 'Strong Zero Double Lemon',
                'brand' => 'Suntory',
                'category' => 'cocktail',
                'default_volume_ml' => 350,
                'default_unit_label' => 'can',
                'abv_percent' => 9.0,
                'barcode' => '4901777192607',
                'serving_presets_json' => [
                    ['label' => '350 ml Can', 'volume_ml' => 350, 'unit_label' => 'can'],
                    ['label' => '500 ml Can', 'volume_ml' => 500, 'unit_label' => 'can'],
                ],
            ],
        ];

        foreach ($items as $item) {
            DrinkCatalogItem::query()->updateOrCreate(
                ['id' => $item['id']],
                array_merge($item, ['user_id' => null]),
            );
        }
    }
}
