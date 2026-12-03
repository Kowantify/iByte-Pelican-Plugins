<?php

declare(strict_types=1);

$root = dirname(__DIR__);
$tag = getenv('RELEASE_TAG');
foreach (['iByte-Restic/panel-plugin', 'iByte-PrometheusExporter/panel-plugin', 'iByte-PrometheusExporterAddon-Restic/panel-plugin', 'iByte-MinecraftManager/plugin', 'iByte-EggChanger'] as $path) {
    $manifest = json_decode(file_get_contents($root.'/'.$path.'/plugin.json'), true, flags: JSON_THROW_ON_ERROR);
    if ($tag === $manifest['id'].'-v'.$manifest['version']) {
        echo 'project='.explode('/', $path)[0]."\n";
        exit(0);
    }
}
throw new RuntimeException('Release tag does not match any maintained plugin manifest');
