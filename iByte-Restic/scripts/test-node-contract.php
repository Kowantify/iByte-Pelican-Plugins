<?php

declare(strict_types=1);

require dirname(__DIR__).'/panel-plugin/src/Nodes/NodeContract.php';

use IByte\Restic\Nodes\NodeContract;

$checks = 0;
$check = function (bool $condition, string $message) use (&$checks): void {
    if (! $condition) {
        throw new RuntimeException($message);
    }
    $checks++;
};
$id = 'fixture.node+id';
foreach (['1.0.0-rc.1', '1.0.0-rc.3', '1.0.0', '1.8.5'] as $wings) {
    foreach (['3.0.0-preview.2', '3.0.1', '3.2.0'] as $addon) {
        $check(NodeContract::matchesIdentity('Pelican Wings/v'.$wings.'+ibyte.'.$addon.' (id:'.$id.')', $id), 'Compatible release label rejected');
    }
}
foreach ([
    '',
    'Pelican Wings/v1.0.0-rc.3 (id:'.$id.')',
    'Pelican Wings/v1.0.0-rc.3+ibyte.3.0.1 (id:other)',
    'Pelican Wings/v1.0.0-rc.3+ibyte.3.0.1 (id:fixtureXnode+id)',
    'Pelican Wings/v1.0.0-rc.3+ibyte.3.0.1 (id:'.$id.")\n",
    'unexpected Pelican Wings/v1.0.0-rc.3+ibyte.3.0.1 (id:'.$id.')',
] as $header) {
    $check(! NodeContract::matchesIdentity($header, $id), 'Untrusted identity accepted');
}
$check(! NodeContract::matchesIdentity('Pelican Wings/v1.0.0+ibyte.3.0.1 (id:)', ''), 'Empty token identity accepted');
foreach (['3.0.0-preview.2', '3.0.1', '4.0.0'] as $label) {
    $check(NodeContract::ready(['version' => $label, 'protocol' => 1, 'ready' => true]), 'Protocol 1 rejected because its release label changed');
}
foreach ([[], ['ready' => true], ['protocol' => 1], ['protocol' => 2, 'ready' => true],
    ['protocol' => '1', 'ready' => true], ['protocol' => 1, 'ready' => false], ['protocol' => 1, 'ready' => 1]] as $state) {
    $check(! NodeContract::ready($state), 'Missing, unsupported or malformed readiness accepted');
}
echo 'PASS '.$checks." node identity and protocol compatibility checks\n";
