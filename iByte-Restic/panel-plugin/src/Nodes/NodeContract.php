<?php

namespace IByte\Restic\Nodes;

/** Compatibility follows the wire protocol and operation capabilities, not release labels. */
final class NodeContract
{
    public static function matchesIdentity(string $header, string $tokenId): bool
    {
        // Keep the authenticated node identity and addon marker. Both upstream
        // Wings and addon release numbers may advance without changing protocol 1.
        return $tokenId !== '' && preg_match(
            '~\APelican Wings/v[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?\+ibyte\.[0-9A-Za-z.-]+ \(id:'.preg_quote($tokenId, '~').'\)\z~D',
            $header
        ) === 1;
    }

    public static function ready(array $state): bool
    {
        return ($state['protocol'] ?? null) === 1 && ($state['ready'] ?? null) === true;
    }
}
