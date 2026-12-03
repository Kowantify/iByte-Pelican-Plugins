<?php

declare(strict_types=1);

// Package a new upstream build without overwriting the previous node delivery.
$root = dirname(__DIR__);
$upstream = 'v1.0.0-rc.3';
$addon = '3.0.0-preview.2';
$artifacts = $root.'/.build/release-artifacts';
$nodeFiles = [];
foreach (['amd64', 'arm64'] as $arch) {
    $nodeFiles[] = 'ibyte-pelican-wings-restic-'.$upstream.'-v'.$addon.'-linux-'.$arch;
    $nodeFiles[] = 'ibyte-node-tool-v'.$addon.'-linux-'.$arch;
    $restic = 'restic-0.19.1-linux-'.$arch;
    $expected = $arch === 'amd64' ? '213c76cd0690f8a7b6611c62333f4460d97ef66ebeb8bf49bc4dfc0a632d2ce4' : 'fe3271a5c5cf6f9302a3955dab28dc1e2b3913dcffa860dce55af56a70aed783';
    $old = $root.'/release/Wings Installer/payload/'.$restic;
    if (! is_file($artifacts.'/'.$restic)) {
        if (! is_file($old) || ! hash_equals($expected, hash_file('sha256', $old)) || ! copy($old, $artifacts.'/'.$restic)) {
            throw new RuntimeException('Verified unchanged Restic runtime is unavailable: '.$restic);
        }
    }
    if (! hash_equals($expected, hash_file('sha256', $artifacts.'/'.$restic))) {
        throw new RuntimeException('Private Restic runtime changed: '.$restic);
    }
    $nodeFiles[] = $restic;
}
sort($nodeFiles, SORT_STRING);
$manifest = '';
foreach ($nodeFiles as $file) {
    if (! is_file($artifacts.'/'.$file) || substr(file_get_contents($artifacts.'/'.$file, false, null, 0, 4), 0, 4) !== "\x7fELF") {
        throw new RuntimeException('Build the Linux artifact first: '.$file);
    }
    $manifest .= hash_file('sha256', $artifacts.'/'.$file).'  '.$file."\n";
}
file_put_contents($artifacts.'/NODE-SHA256SUMS', $manifest);
$inner = str_replace("\r\n", "\n", file_get_contents($root.'/scripts/install-wings-restic.sh'));
foreach (['__IBYTE_NODE_MANIFEST_SHA256__', '__IBYTE_DEFAULT_RELEASE_URL__'] as $placeholder) {
    if (substr_count($inner, $placeholder) !== 1) {
        throw new RuntimeException('Unexpected installer template');
    }
}
file_put_contents($artifacts.'/install-wings-restic.sh', str_replace(
    ['__IBYTE_NODE_MANIFEST_SHA256__', '__IBYTE_DEFAULT_RELEASE_URL__'], [hash('sha256', $manifest), ''], $inner
));
$releaseUrl = '';
$wingsLicense = is_file($root.'/.build/wings-release/LICENSE') ? $root.'/.build/wings-release/LICENSE' : $root.'/.build/wings-rc3/LICENSE';
$nodeLicenses = ['iByte Restic' => file_get_contents($root.'/LICENSE'), 'Pelican Wings' => file_get_contents($wingsLicense)];
$wingsInstallerDirectory = $root.'/release/Wings Installer '.$upstream;
require $root.'/scripts/package-installer.php';
file_put_contents($wingsInstallerDirectory.'/README.md', "\nThis delivery uses Pelican Wings **".$upstream."** with the existing Restic protocol 1 addon **".$addon."**. It accepts official rc.1/rc.2/rc.3 binaries or the current binary recorded by the iByte installer. Unknown custom builds are preserved. Exact target hashes verify downloaded bytes; compatibility at runtime follows protocol and capabilities.\n\nRun one node at a time after active backup, restore, transfer and maintenance jobs finish. Keep /etc/pelican and /var/lib/ibyte-restic-installer intact. Revert to the previous addon with `sudo bash install.sh --allow-preview --node-id NUMBER --rollback-previous`. The separate --rollback option restores the original stock binary.\n\nThis is an RC upstream release. Builds and fixture tests do not establish a new production restore acceptance claim.\n", FILE_APPEND);
$zipPath = $root.'/release/ibyte-restic-wings-'.$upstream.'-v'.$addon.'.zip';
$zip = new ZipArchive;
if ($zip->open($zipPath, ZipArchive::CREATE | ZipArchive::OVERWRITE) !== true) {
    throw new RuntimeException('Cannot create Wings update archive');
}
foreach (new RecursiveIteratorIterator(new RecursiveDirectoryIterator($wingsInstallerDirectory, FilesystemIterator::SKIP_DOTS)) as $file) {
    if (! $file->isFile()) {
        continue;
    }
    $name = 'Wings Installer/'.str_replace('\\', '/', substr($file->getPathname(), strlen($wingsInstallerDirectory) + 1));
    $zip->addFile($file->getPathname(), $name);
    $zip->setMtimeName($name, 1795046400);
    $zip->setExternalAttributesName($name, ZipArchive::OPSYS_UNIX, (str_ends_with($name, '.sh') || str_contains($name, '-linux-') ? 0100755 : 0100644) << 16);
}
if (! $zip->close()) {
    throw new RuntimeException('Cannot finish Wings update archive');
}
echo basename($zipPath).' '.hash_file('sha256', $zipPath)."\n";
