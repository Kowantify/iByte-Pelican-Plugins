<?php

declare(strict_types=1);

// Source-only native plugin packaging. Run from a reviewed checkout.
$repo = dirname(__DIR__);
$sources = [
    'iByte-Restic' => 'panel-plugin',
    'iByte-PrometheusExporter' => 'panel-plugin',
    'iByte-PrometheusExporterAddon-Restic' => 'panel-plugin',
    'iByte-MinecraftManager' => 'plugin',
    'iByte-EggChanger' => '.',
];
$project = $argv[1] ?? '';
if (!isset($sources[$project])) {
    throw new RuntimeException('Choose a project: '.implode(', ', array_keys($sources)));
}
$root = $repo.'/'.$project;
$source = $root.'/'.$sources[$project];
$manifest = json_decode(file_get_contents($source.'/plugin.json'), true, flags: JSON_THROW_ON_ERROR);
$id = $manifest['id'] ?? '';
$version = $manifest['version'] ?? '';
if (!preg_match('/^ibyte-[a-z0-9-]+$/D', $id) || !preg_match('/^\d+\.\d+\.\d+(?:-[a-zA-Z0-9.-]+)?$/D', $version) || isset($manifest['meta'])) {
    throw new RuntimeException('Invalid distribution manifest');
}
$tag = getenv('RELEASE_TAG');
if ($tag && $tag !== $id.'-v'.$version) {
    throw new RuntimeException('Tag does not match the source manifest');
}
$output = $repo.'/dist';
if (!is_dir($output)) { mkdir($output, 0700, true); }
$target = $output.'/'.$id.'-v'.$version.'.zip';
$temporary = tempnam($output, '.package-');
$files = ['plugin.json' => $source.'/plugin.json', 'LICENSE' => $root.'/LICENSE'];
// Explicit payload roots keep scripts, fixtures, private files and reports out.
foreach (['src', 'resources', 'database', 'config', 'lang'] as $directory) {
    if (!is_dir($source.'/'.$directory)) { continue; }
    foreach (new RecursiveIteratorIterator(new RecursiveDirectoryIterator($source.'/'.$directory, FilesystemIterator::SKIP_DOTS)) as $file) {
        if (!$file->isFile() || $file->isLink()) { throw new RuntimeException('Non-regular package input'); }
        $relative = str_replace('\\', '/', substr($file->getPathname(), strlen($source) + 1));
        if (!preg_match('/\.(?:php|json|css|js|svg)$/D', $relative) || preg_match('~(?:^|/)(?:tests|vendor|node_modules|secrets|\.env)(?:/|$)~', $relative)) {
            throw new RuntimeException('Unexpected package input: '.$relative);
        }
        $files[$relative] = $file->getPathname();
    }
}
ksort($files, SORT_STRING);
// Source mtimes change on release; avoid stale PHP opcode caches across versions.
$epoch = getenv('SOURCE_DATE_EPOCH');
if ($epoch !== false && !ctype_digit($epoch)) { throw new RuntimeException('Invalid SOURCE_DATE_EPOCH'); }
if ($epoch === false) {
    $process = proc_open(['git', 'log', '-1', '--format=%ct', '--', $project], [1 => ['pipe', 'w'], 2 => ['pipe', 'w']], $pipes, $repo);
    if (!is_resource($process)) { throw new RuntimeException('Cannot read commit time'); }
    $epoch = trim(stream_get_contents($pipes[1]));
    fclose($pipes[1]); fclose($pipes[2]);
    if (proc_close($process) !== 0 || !ctype_digit($epoch)) { throw new RuntimeException('Commit time unavailable'); }
}
$mtime = max(315532800, (int) $epoch);
$zip = new ZipArchive;
if ($zip->open($temporary, ZipArchive::CREATE | ZipArchive::OVERWRITE) !== true) { throw new RuntimeException('Cannot create ZIP'); }
foreach ($files as $relative => $path) {
    $entry = $id.'/'.$relative;
    $zip->addFromString($entry, str_replace("\r\n", "\n", file_get_contents($path)));
    $zip->setCompressionName($entry, ZipArchive::CM_DEFLATE, 9);
    $zip->setMtimeName($entry, $mtime);
    $zip->setExternalAttributesName($entry, ZipArchive::OPSYS_UNIX, 0100644 << 16);
}
if (!$zip->close()) { throw new RuntimeException('ZIP close failed'); }
$sha = hash_file('sha256', $temporary);
if (is_file($target) && !hash_equals(hash_file('sha256', $target), $sha)) {
    unlink($temporary);
    throw new RuntimeException('Different same-version artifact exists; bump the version');
}
if (is_file($target)) {
    unlink($temporary); // Identical existing package stays untouched.
} elseif (!rename($temporary, $target)) {
    throw new RuntimeException('Cannot finalize ZIP; temporary package preserved');
}
file_put_contents($target.'.sha256', $sha.'  '.basename($target)."\n");
echo basename($target).' '.count($files).' files; SHA-256 '.$sha."\n";
