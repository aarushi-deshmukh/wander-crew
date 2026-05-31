import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../providers/notes_provider.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final String tripId;
  final String? noteId; // Can be passed directly or fetched via GoRouterState

  const NoteEditorScreen({
    super.key,
    required this.tripId,
    this.noteId,
  });

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  
  String? _noteId;
  bool _isSaving = false;
  bool _initialized = false;
  bool _isPinned = false;

  @override
  void initState() {
    super.initState();
    _noteId = widget.noteId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      // Get the note ID from the GoRouter query parameter if not injected
      final routerState = GoRouterState.of(context);
      _noteId ??= routerState.uri.queryParameters['id'];
      
      if (_noteId != null) {
        // Load note details
        final notesAsync = ref.read(notesProvider(widget.tripId));
        notesAsync.whenData((notes) {
          final note = notes.firstWhere((n) => n.id == _noteId);
          _titleController.text = note.title;
          _contentController.text = note.content;
          _isPinned = note.pinned;
        });
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    
    if (title.isEmpty && content.isEmpty) {
      context.pop();
      return;
    }

    setState(() => _isSaving = true);

    try {
      final actualTitle = title.isEmpty ? 'Untitled Note' : title;
      await ref.read(notesProvider(widget.tripId).notifier).saveNote(
            noteId: _noteId,
            title: actualTitle,
            content: content,
          );
      
      // Auto save notification
      if (mounted) {
        setState(() => _isSaving = false);
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    }
  }

  void _insertFormatting(String symbol) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    
    if (selection.start == -1) {
      _contentController.text = text + symbol;
      return;
    }

    final newText = text.replaceRange(selection.start, selection.end, symbol);
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: selection.start + symbol.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final charCount = _contentController.text.length;
    final wordCount = _contentController.text.isEmpty
        ? 0
        : _contentController.text.trim().split(RegExp(r'\s+')).length;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: AppSizes.iconSm, color: AppColors.textPrimary),
          onPressed: _saveNote,
        ),
        title: Text(
          _noteId == null ? 'New Note' : 'Edit Note',
          style: AppTypography.titleLg,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _isPinned ? AppColors.accent : AppColors.textPrimary,
            ),
            onPressed: () {
              setState(() {
                _isPinned = !_isPinned;
              });
              if (_noteId != null) {
                ref.read(notesProvider(widget.tripId).notifier).togglePin(_noteId!, !_isPinned);
              }
            },
          ),
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveNote,
              child: Text(
                'Save',
                style: AppTypography.labelLg.copyWith(color: AppColors.accent),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Text Editors ───────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    style: AppTypography.headlineLg.copyWith(fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      hintText: 'Note title...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: AppColors.textTertiary),
                    ),
                    maxLines: 1,
                    textInputAction: TextInputAction.next,
                  ),
                  const Divider(color: AppColors.border),
                  TextField(
                    controller: _contentController,
                    style: AppTypography.bodyLg.copyWith(height: 1.5),
                    decoration: const InputDecoration(
                      hintText: 'Start writing your story or log plans...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: AppColors.textTertiary),
                    ),
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom Toolbar ─────────────────────────────────
          Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 8,
              top: 8,
              left: AppSizes.pagePadding,
              right: AppSizes.pagePadding,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              border: const Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.format_bold, color: AppColors.textSecondary),
                  onPressed: () => _insertFormatting('**bold**'),
                ),
                IconButton(
                  icon: const Icon(Icons.format_italic, color: AppColors.textSecondary),
                  onPressed: () => _insertFormatting('_italic_'),
                ),
                IconButton(
                  icon: const Icon(Icons.format_list_bulleted, color: AppColors.textSecondary),
                  onPressed: () => _insertFormatting('\n- '),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today_outlined, color: AppColors.textSecondary, size: 20),
                  onPressed: () {
                    final todayStr = '\n📅 ${DateTime.now().toString().split(' ').first}: ';
                    _insertFormatting(todayStr);
                  },
                ),
                const Spacer(),
                Text(
                  '$wordCount words | $charCount chars',
                  style: AppTypography.caption.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
