// lib/features/notes/knowledge_utils.dart
// Pure-Dart parsers for Stage 3 Knowledge Notes:
//   - [[Wiki-Links]] extraction & bidirectional backlinks
//   - Q: / A: flashcard block parser
//   - Word count & reading time estimation
//   - Deterministic Knowledge Graph node & edge builder

import 'dart:convert';
import 'dart:math' as math;

import '../../data/db/mxcro_database.dart';

class FlashcardItem {
  const FlashcardItem({
    required this.noteId,
    required this.noteTitle,
    required this.question,
    required this.answer,
  });

  final String noteId;
  final String noteTitle;
  final String question;
  final String answer;
}

class GraphNode {
  const GraphNode({
    required this.note,
    required this.x,
    required this.y,
    required this.linkDegree,
  });

  final Note note;
  // Normalized coordinates in [0.0, 1.0] canvas space
  final double x;
  final double y;
  final int linkDegree;
}

class GraphEdge {
  const GraphEdge({required this.fromId, required this.toId});

  final String fromId;
  final String toId;
}

class KnowledgeGraphData {
  const KnowledgeGraphData({required this.nodes, required this.edges});

  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
}

class NoteStats {
  const NoteStats({required this.words, required this.readingMinutes});

  final int words;
  final int readingMinutes;
}

class NoteVersionSnapshot {
  const NoteVersionSnapshot({
    required this.timestamp,
    required this.title,
    required this.rawText,
  });

  final DateTime timestamp;
  final String title;
  final String rawText;
}

abstract final class KnowledgeUtils {
  static final _wikiLinkRegex = RegExp(r'\[\[([^\[\]\n]+)\]\]');

  /// Extracts unique `[[Wiki-Link]]` target titles preserving appearance order.
  static List<String> extractWikiLinks(String rawText) {
    final seen = <String>{};
    final out = <String>[];
    for (final m in _wikiLinkRegex.allMatches(rawText)) {
      final target = m.group(1)?.trim() ?? '';
      if (target.isNotEmpty && seen.add(target.toLowerCase())) {
        out.add(target);
      }
    }
    return out;
  }

  /// Finds notes that contain `[[targetTitle]]` linking back to the active note.
  static List<Note> findBacklinks(Note target, List<Note> allNotes) {
    final targetName = target.title.trim().toLowerCase();
    if (targetName.isEmpty) return const [];
    return [
      for (final n in allNotes)
        if (n.id != target.id &&
            extractWikiLinks(n.rawText)
                .any((link) => link.toLowerCase() == targetName))
          n,
    ];
  }

  /// Extracts `Q:` / `A:` study pairs across all active notes.
  static List<FlashcardItem> extractFlashcards(List<Note> notes) {
    final cards = <FlashcardItem>[];
    for (final note in notes) {
      final lines = note.rawText.split('\n');
      String? pendingQ;
      final aBuffer = StringBuffer();

      void flush() {
        if (pendingQ != null &&
            pendingQ!.trim().isNotEmpty &&
            aBuffer.toString().trim().isNotEmpty) {
          cards.add(FlashcardItem(
            noteId: note.id,
            noteTitle: note.title.isEmpty ? 'Untitled' : note.title,
            question: pendingQ!.trim(),
            answer: aBuffer.toString().trim(),
          ));
        }
        pendingQ = null;
        aBuffer.clear();
      }

      for (final rawLine in lines) {
        final line = rawLine.trim();
        if (line.startsWith('Q:') || line.startsWith('q:')) {
          flush();
          pendingQ = line.substring(2);
        } else if ((line.startsWith('A:') || line.startsWith('a:')) &&
            pendingQ != null) {
          if (aBuffer.isNotEmpty) aBuffer.writeln();
          aBuffer.write(line.substring(2).trim());
        } else if (pendingQ != null && aBuffer.isNotEmpty && line.isNotEmpty) {
          aBuffer.writeln();
          aBuffer.write(line);
        } else if (line.isEmpty && aBuffer.isNotEmpty) {
          flush();
        }
      }
      flush();
    }
    return cards;
  }

  static NoteStats computeStats(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return const NoteStats(words: 0, readingMinutes: 0);
    final words = trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final mins = math.max(1, (words / 200).ceil());
    return NoteStats(words: words, readingMinutes: mins);
  }

  static List<NoteVersionSnapshot> parseHistory(String versionHistoryJson) {
    if (versionHistoryJson.isEmpty) return const [];
    try {
      final raw = jsonDecode(versionHistoryJson) as List;
      return [
        for (final item in raw)
          if (item is Map)
            NoteVersionSnapshot(
              timestamp: DateTime.fromMillisecondsSinceEpoch(
                (item['ts'] as num?)?.toInt() ?? 0,
              ),
              title: (item['title'] as String?) ?? '',
              rawText: (item['rawText'] as String?) ?? '',
            ),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Builds a deterministic phyllotaxis + degree-weighted node layout for the Graph view.
  static KnowledgeGraphData buildKnowledgeGraph(List<Note> notes) {
    if (notes.isEmpty) {
      return const KnowledgeGraphData(nodes: [], edges: []);
    }

    final byTitle = <String, Note>{};
    for (final n in notes) {
      final key = n.title.trim().toLowerCase();
      if (key.isNotEmpty) byTitle[key] = n;
    }

    final edges = <GraphEdge>[];
    final degree = <String, int>{for (final n in notes) n.id: 0};

    for (final n in notes) {
      for (final link in extractWikiLinks(n.rawText)) {
        final target = byTitle[link.toLowerCase()];
        if (target != null && target.id != n.id) {
          edges.add(GraphEdge(fromId: n.id, toId: target.id));
          degree[n.id] = (degree[n.id] ?? 0) + 1;
          degree[target.id] = (degree[target.id] ?? 0) + 1;
        }
      }
    }

    final count = notes.length;
    final nodes = <GraphNode>[];
    const goldenAngle = 2.399963229728653;

    for (var i = 0; i < count; i++) {
      final note = notes[i];
      if (count == 1) {
        nodes.add(GraphNode(
          note: note,
          x: 0.5,
          y: 0.5,
          linkDegree: degree[note.id] ?? 0,
        ));
        continue;
      }
      final radius = 0.14 + 0.30 * math.sqrt((i + 0.5) / count);
      final theta = i * goldenAngle;
      nodes.add(GraphNode(
        note: note,
        x: (0.5 + radius * math.cos(theta)).clamp(0.1, 0.9),
        y: (0.5 + radius * math.sin(theta)).clamp(0.1, 0.9),
        linkDegree: degree[note.id] ?? 0,
      ));
    }

    return KnowledgeGraphData(nodes: nodes, edges: edges);
  }
}
