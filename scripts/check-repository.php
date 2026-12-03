<?php

declare(strict_types=1);

$root = dirname(__DIR__);
chdir($root);
$process = proc_open(['git', 'ls-files', '--cached', '--others', '--exclude-standard', '-z'], [1 => ['pipe', 'w'], 2 => ['pipe', 'w']], $pipes);
if (!is_resource($process)) { throw new RuntimeException('Git is required'); }
$files = array_unique(array_filter(explode("\0", stream_get_contents($pipes[1]))));
fclose($pipes[1]); fclose($pipes[2]);
if (proc_close($process) !== 0) { throw new RuntimeException('Cannot enumerate source'); }
$errors = [];
$php = 0; $markdown = 0; $manifests = 0;
foreach ($files as $file) {
    if (!is_file($file)) { continue; }
    if (str_ends_with($file, '.php')) {
        $lint = proc_open([PHP_BINARY, '-l', $file], [1 => ['pipe', 'w'], 2 => ['pipe', 'w']], $output);
        $message = stream_get_contents($output[1]).stream_get_contents($output[2]);
        fclose($output[1]); fclose($output[2]);
        if (proc_close($lint) !== 0) { $errors[] = trim($message); }
        $php++;
    }
    if (basename($file) === 'plugin.json') {
        $data = json_decode(file_get_contents($file), true, flags: JSON_THROW_ON_ERROR);
        foreach (['id', 'version', 'panel_version', 'namespace', 'class'] as $key) {
            if (empty($data[$key])) { $errors[] = $file.': missing '.$key; }
        }
        if (isset($data['meta'])) { $errors[] = $file.': contains runtime metadata'; }
        $manifests++;
    }
    if (str_ends_with($file, '.md')) {
        $markdown++;
        preg_match_all('/\[[^\]\n]*\]\((<[^>]+>|[^)\n]+)\)/', file_get_contents($file), $links);
        foreach ($links[1] as $link) {
            $link = trim($link, '<>');
            if (preg_match('~^(?:[a-zA-Z][a-zA-Z0-9+.-]*:|/|#)~', $link)) { continue; }
            $link = rawurldecode(explode('#', $link, 2)[0]);
            if ($link !== '' && !file_exists(dirname($file).'/'.$link)) { $errors[] = $file.': missing link '.$link; }
        }
    }
}
if ($manifests !== 5) { $errors[] = 'Expected exactly five maintained plugin manifests'; }
foreach ($errors as $error) { fwrite(STDERR, $error."\n"); }
if ($errors) { exit(1); }
echo "PASS: $php PHP syntax files, $markdown Markdown files, five plugin manifests. No native runtime acceptance implied.\n";
