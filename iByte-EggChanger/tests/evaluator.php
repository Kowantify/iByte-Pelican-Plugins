<?php

declare(strict_types=1);

require dirname(__DIR__).'/src/Packages/EvaluatorRules.php';
$rules = new class extends IByte\EggChanger\Packages\EvaluatorRules {};
$cases = [
    'inclusive boundary' => [2048, 4096, 2048, 4096, true],
    'insufficient memory' => [2047, 4096, 2048, 4096, false],
    'insufficient disk' => [2048, 4095, 2048, 4096, false],
    'zero minimum' => [1, 1, 0, 0, true],
    'native unlimited' => [0, 0, 8192, 8192, true],
    'unlimited memory does not waive disk' => [0, 1, 8192, 8192, false],
    'invalid allocation is not unlimited' => ['invalid', 0, 1, 1, false],
    'negative allocation is not unlimited' => [-1, 0, 1, 1, false],
    'dimensions must qualify in one package' => [2048, 2048, 1024, 4096, false],
];
foreach ($cases as $name => [$memory, $disk, $minMemory, $minDisk, $expected]) {
    $server = (object) ['memory' => $memory, 'disk' => $disk];
    $package = (object) ['min_memory_mb' => $minMemory, 'min_disk_mb' => $minDisk];
    if ($rules->qualifies($server, $package) !== $expected) { throw new RuntimeException($name); }
}
echo 'PASS '.count($cases)." eligibility boundary cases; no native switch acceptance implied.\n";
