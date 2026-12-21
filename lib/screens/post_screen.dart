import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';

import '../models/category.dart';
import '../models/post.dart';
import '../main.dart';
import '../services/category_cache.dart';
import '../services/photo_service.dart';
import '../theme/app_theme.dart';
import '../widgets/corkboard_background.dart';
import '../widgets/new_category_sheet.dart';
import '../widgets/pressable.dart';

class PostScreen extends StatefulWidget {
  final Post? existing;
  final ValueChanged<String>? onPosted;
  const PostScreen({super.key, this.existing, this.onPosted});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final _key = GlobalKey<FormState>();
  final _photos = PhotoService();

  late final _title = TextEditingController(text: widget.existing?.title);
  late final _location =
      TextEditingController(text: widget.existing?.location);
  late final _contact = TextEditingController(
      text: widget.existing?.contact ?? currentUser()?.email);
  late final _description =
      TextEditingController(text: widget.existing?.description);

  late String _type = widget.existing?.type ?? 'lost';
  late String _category = widget.existing?.category ?? 'Other';
  late String _photo = widget.existing?.photo ?? '';
  late DateTime _date = widget.existing?.dateTime ?? DateTime.now();

  late bool _pickedByHand = widget.existing != null;
  Category? _autoSorted;
  bool _saving = false;
  bool _done = false;

  bool get _editing => widget.existing != null;

  static const _places = [
    'Library',
    'Cafeteria',
    'Gym',
    'Main gate',
    'Lecture hall',
    'Lab',
    'Parking',
    'Bus stop',
  ];

  @override
  void initState() {
    super.initState();
    CategoryCache.refresh().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _contact.dispose();
    _description.dispose();
    super.dispose();
  }

  void _onTitleChanged(String text) {
    if (_pickedByHand) return;
    final found = Category.detect(text, CategoryCache.current);
    final name = found?.name ?? 'Other';
    if (name != _category) {
      setState(() {
        _category = name;
        _autoSorted = found;
      });
    }
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(18),
        decoration: stickerBox(color: AppTheme.paper, radius: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add a photo', style: AppTheme.marker(24)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _SourceButton(
                    icon: Icons.photo_camera_rounded,
                    label: 'Camera',
                    color: AppTheme.lost,
                    onTap: () => Navigator.pop(context, ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SourceButton(
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    color: AppTheme.sky,
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                ),
              ],
            ),
          ],
        ),
      ).animate().slideY(begin: 0.3, curve: Curves.easeOutBack),
    );
    if (source == null) return;
    try {
      final photo = await _photos.pick(source);
      if (photo != null && mounted) setState(() => _photo = photo);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _newCategory() async {
    final created = await showNewCategorySheet(context);
    if (created != null && mounted) {
      setState(() {
        _category = created.name;
        _pickedByHand = true;
        _autoSorted = null;
      });
    }
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    final user = currentUser()!;
    setState(() => _saving = true);

    final post = Post(
      id: widget.existing?.id ?? newPostId(_type),
      type: _type,
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      location: _location.text.trim(),
      date: Post.formatDate(_date),
      contact: _contact.text.trim(),
      resolved: widget.existing?.resolved ?? false,
      ownerId: widget.existing?.ownerId ?? user.uid,
      ownerEmail: widget.existing?.ownerEmail ?? user.email ?? '',
      photo: _photo,
    );

    try {
      if (_editing) {
        await updatePost(post);
        if (mounted) Navigator.pop(context, post);
        return;
      }
      await addPost(post);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _done = true;
      });

      await Future.delayed(const Duration(milliseconds: 1700));
      widget.onPosted?.call(_type);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.typeColor(_type);
    final form = Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
        children: [
          if (!_editing)
            Text('Pin a note', style: AppTheme.marker(36))
                .animate()
                .fadeIn()
                .slideX(begin: -0.1),
          const SizedBox(height: 12),
          _typeSwitch(),
          const SizedBox(height: 18),
          _photoPicker(color),
          const SizedBox(height: 18),
          TextFormField(
            controller: _title,
            onChanged: _onTitleChanged,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: _type == 'lost' ? 'What did you lose?' : 'What did you find?',
              hintText: 'e.g. Gold hoop earrings',
              prefixIcon: const Icon(Icons.label_rounded),
            ),
            validator: (v) =>
                (v == null || v.trim().length < 3) ? 'Add a short title' : null,
          ),
          const SizedBox(height: 10),
          _categoryPicker(),
          const SizedBox(height: 16),
          TextFormField(
            controller: _location,
            decoration: InputDecoration(
              labelText: _type == 'lost' ? 'Where did you last see it?' : 'Where did you find it?',
              prefixIcon: const Icon(Icons.place_rounded),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Location is required' : null,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in _places)
                ActionChip(
                  label: Text(p, style: const TextStyle(fontSize: 12)),
                  avatar: const Icon(Icons.add_location_alt_rounded, size: 15),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppTheme.ink, width: 1.2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  onPressed: () => setState(() => _location.text = p),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Pressable(
            onTap: _pickDate,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date',
                prefixIcon: Icon(Icons.event_rounded),
                suffixIcon: Icon(Icons.edit_calendar_rounded),
              ),
              child: Text(Post.formatDate(_date),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _contact,
            decoration: const InputDecoration(
              labelText: 'How can people reach you?',
              hintText: 'Email or phone',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Contact is required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Details (optional)',
              hintText: 'Colour, brand, stickers, anything that helps',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: color),
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white))
                : Icon(_editing ? Icons.save_rounded : Icons.push_pin_rounded),
            label: Text(_editing ? 'Save changes' : 'Pin it to the board'),
          ),
        ]
            .animate(interval: 40.ms)
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.08, curve: Curves.easeOutCubic),
      ),
    );

    final body = CorkboardBackground(
      tint: Color.lerp(AppTheme.paper, AppTheme.noteTint(_type), 0.45),
      child: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: _done ? _successView(color) : form,
        ),
      ),
    );

    if (!_editing) return body;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit post'),
        backgroundColor: Color.lerp(AppTheme.paper, AppTheme.noteTint(_type), 0.45),
      ),
      body: body,
    );
  }

  Widget _typeSwitch() {
    return Container(
      height: 58,
      decoration: stickerBox(color: Colors.white, radius: 18),
      child: LayoutBuilder(builder: (context, box) {
        final half = box.maxWidth / 2;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutBack,
              left: _type == 'lost' ? 5 : half + 1,
              top: 5,
              bottom: 5,
              width: half - 6,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: AppTheme.typeColor(_type),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppTheme.ink, width: 2),
                ),
              ),
            ),
            Row(
              children: [
                for (final t in ['lost', 'found'])
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _editing ? null : () => setState(() => _type = t),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 250),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: _type == t ? Colors.white : AppTheme.inkSoft,
                          ),
                          child: Text(t == 'lost' ? 'I lost something' : 'I found something'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _photoPicker(Color color) {
    final post = _photo.isEmpty
        ? null
        : Post(
            id: 'preview',
            type: _type,
            title: '',
            location: '',
            date: '',
            contact: '',
            ownerId: '',
            ownerEmail: '',
            photo: _photo);
    return Pressable(
      onTap: _pickPhoto,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: post == null ? 130 : 220,
        decoration: stickerBox(color: Colors.white),
        clipBehavior: Clip.antiAlias,
        child: post == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: stickerBox(color: color, radius: 29, shadow: 2),
                    child: const Icon(Icons.add_a_photo_rounded,
                        color: Colors.white, size: 28),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.08, 1.08),
                          duration: 900.ms),
                  const SizedBox(height: 10),
                  const Text('Snap a photo of the item',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const Text('optional, but it helps a lot',
                      style: TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(post.photoBytes!, fit: BoxFit.cover)
                      .animate()
                      .fadeIn()
                      .scale(begin: const Offset(1.1, 1.1)),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Row(
                      children: [
                        _MiniButton(icon: Icons.refresh_rounded, onTap: _pickPhoto),
                        const SizedBox(width: 8),
                        _MiniButton(
                            icon: Icons.delete_rounded,
                            onTap: () => setState(() => _photo = '')),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _categoryPicker() {
    final categories = CategoryCache.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, anim) => SizeTransition(
              sizeFactor: anim,
              child: FadeTransition(opacity: anim, child: child)),
          child: _autoSorted == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  key: ValueKey(_autoSorted!.name),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                              size: 18, color: AppTheme.ink)
                          .animate()
                          .rotate(duration: 600.ms)
                          .scale(curve: Curves.elasticOut, duration: 800.ms),
                      const SizedBox(width: 6),
                      Text.rich(TextSpan(
                        text: 'Sorted into ',
                        children: [
                          TextSpan(
                              text: _autoSorted!.name,
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _autoSorted!.color)),
                        ],
                      )),
                    ],
                  ),
                ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in categories)
              Pressable(
                onTap: () => setState(() {
                  _category = c.name;
                  _pickedByHand = true;
                  _autoSorted = null;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: stickerBox(
                    color: _category == c.name ? c.color : Colors.white,
                    radius: 12,
                    shadow: _category == c.name ? 0 : 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(c.icon,
                          size: 16,
                          color: _category == c.name ? Colors.white : c.color),
                      const SizedBox(width: 5),
                      Text(c.name,
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _category == c.name
                                  ? Colors.white
                                  : AppTheme.ink)),
                    ],
                  ),
                ),
              ),
            Pressable(
              onTap: _newCategory,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.ink, width: 1.6),
                  color: AppTheme.sunny,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16),
                    SizedBox(width: 4),
                    Text('New',
                        style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _successView(Color color) {
    return Center(
      key: const ValueKey('done'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset('assets/lottie/pin_jump.json', width: 180, height: 180),
          Text('Pinned!', style: AppTheme.marker(44, color: color))
              .animate()
              .scale(curve: Curves.elasticOut, duration: 900.ms),
          const SizedBox(height: 6),
          Text(
            _type == 'lost'
                ? 'Fingers crossed someone found it.'
                : 'Thanks for being a good human!',
            style: const TextStyle(color: AppTheme.inkSoft),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _SourceButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 96,
        decoration: stickerBox(color: color),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 34),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MiniButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: stickerBox(color: Colors.white, radius: 19, shadow: 2),
        child: Icon(icon, size: 20),
      ),
    );
  }
}
