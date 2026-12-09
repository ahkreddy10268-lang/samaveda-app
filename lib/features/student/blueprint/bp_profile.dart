import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import 'bp_kit.dart';
import 'bp_shell.dart';
import 'student_data.dart';

IconData profileIcon(ProfileIcon i) => switch (i) {
  ProfileIcon.user => LucideIcons.user,
  ProfileIcon.calendar => LucideIcons.calendar,
  ProfileIcon.phone => LucideIcons.phone,
  ProfileIcon.mail => LucideIcons.mail,
  ProfileIcon.mapPin => LucideIcons.mapPin,
  ProfileIcon.globe => LucideIcons.globe,
};

/// Figma `Profile / Personal Info` (`12475:15426`).
class PersonalInfo extends StatelessWidget {
  const PersonalInfo({super.key, this.tabRoot = false});

  final bool tabRoot;

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final List<ProfileField> fields = d.profile.isNotEmpty
        ? d.profile
        : <ProfileField>[ProfileField('Name', d.name, ProfileIcon.user)];
    return BpPage(
      title: 'Personal Info',
      back: !tabRoot,
      children: <Widget>[
        _AvatarSection(asset: d.avatarProfile, name: d.name),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final ProfileField f in fields) ...<Widget>[
              BpField(
                label: f.label,
                value: f.value,
                icon: profileIcon(f.icon),
              ),
              const SizedBox(height: SvSpace.s12),
            ],
            if (d.father != null || d.mother != null) ...<Widget>[
              _ParentGroup(father: d.father, mother: d.mother),
              const SizedBox(height: SvSpace.s12),
            ],
            if (d.synthetic)
              const BpField(
                label: 'Preferred Language',
                value: 'English',
                icon: LucideIcons.globe,
              )
            else
              Text(
                'Your other details are kept by the academy from your '
                'admission. Contact your branch to correct them.',
                style: Bp.sans(12, color: Bp.muted),
              ),
          ],
        ),
        BpButton(
          'Edit Profile',
          onPressed: () => bpAct(
            context,
            action: 'Editing your profile',
            simulate: () => bpOpen(context, const EditInfo()),
          ),
        ),
      ],
    );
  }
}

class _AvatarSection extends StatelessWidget {
  const _AvatarSection({required this.asset, required this.name});

  final String? asset;
  final String name;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      BpAvatar(size: 80, asset: asset, name: name),
      const SizedBox(height: SvSpace.s8),
      TextButton(
        onPressed: () => showChangePhotoSheet(context),
        style: TextButton.styleFrom(minimumSize: const Size(48, 40)),
        child: Text(
          'Change Photo',
          style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
        ),
      ),
    ],
  );
}

class _ParentGroup extends StatelessWidget {
  const _ParentGroup({this.father, this.mother});

  final String? father;
  final String? mother;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(SvSpace.s12),
    decoration: Bp.sandCard(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'PARENT DETAILS',
          style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
        ),
        if (father case final String f) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          _ParentRow('Father', f),
        ],
        if (mother case final String m) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          _ParentRow('Mother', m),
        ],
      ],
    ),
  );
}

class _ParentRow extends StatelessWidget {
  const _ParentRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: <Widget>[
      Flexible(child: Text(label, style: Bp.sans(12))),
      const SizedBox(width: SvSpace.s12),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: Bp.sans(12, weight: Bp.semi),
        ),
      ),
    ],
  );
}

/// Figma `Profile / Sheet — Change Photo` (the sheet part of `12558:76592`).
Future<void> showChangePhotoSheet(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Change Photo',
  children: (BuildContext sheet) {
    void act(String what) {
      Navigator.pop(sheet);
      bpAct(
        context,
        action: what,
        simulate: () =>
            showSvToast(context, 'Preview: $what — no photo is changed.'),
      );
    }

    return <Widget>[
      BpSheetAction(
        icon: LucideIcons.camera,
        label: 'Take Photo',
        onTap: () => act('Taking a photo'),
      ),
      BpSheetAction(
        icon: LucideIcons.image,
        label: 'Choose from Gallery',
        onTap: () => act('Choosing a photo'),
      ),
      BpSheetAction(
        icon: LucideIcons.trash2,
        label: 'Remove Photo',
        danger: true,
        onTap: () => act('Removing your photo'),
      ),
      const SizedBox(height: SvSpace.s8),
      BpButton('Cancel', outlined: true, onPressed: () => Navigator.pop(sheet)),
    ];
  },
);

/// Figma `Profile / Edit Info` (`12558:76470`): the same fields, editable,
/// with "Save Changes". Leaving with changes asks `Dialog — Save Changes`.
class EditInfo extends StatefulWidget {
  const EditInfo({super.key});

  @override
  State<EditInfo> createState() => _EditInfoState();
}

class _EditInfoState extends State<EditInfo> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final List<TextEditingController> _c;
  late final StudentData _d = StudentScope.of(context).data;
  bool _dirty = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _c = <TextEditingController>[
      for (final ProfileField f in _d.profile)
        TextEditingController(text: f.value),
      TextEditingController(text: 'English'),
    ];
  }

  @override
  void dispose() {
    for (final TextEditingController c in _c) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const EditSuccess()),
    );
  }

  Future<void> _leave() async {
    final NavigatorState nav = Navigator.of(context);
    final bool save = await showBpDialog(
      context,
      icon: LucideIcons.save,
      title: 'Save Changes?',
      message:
          'Do you want to save the changes you made to your profile '
          'information?',
      confirm: 'Save',
      cancel: 'Discard',
    );
    if (save) {
      _save();
    } else {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dirty,
    onPopInvokedWithResult: (bool didPop, _) {
      if (!didPop) _leave();
    },
    child: BpPage(
      title: 'Edit Profile',
      children: <Widget>[
        _AvatarSection(asset: _d.avatarProfile, name: _d.name),
        Form(
          key: _form,
          onChanged: () => setState(() => _dirty = true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < _d.profile.length; i++) ...<Widget>[
                BpTextField(
                  label: _d.profile[i].label,
                  controller: _c[i],
                  icon: profileIcon(_d.profile[i].icon),
                  maxLines: _d.profile[i].icon == ProfileIcon.mapPin ? 2 : 1,
                  validator: (String? v) => (v ?? '').trim().isEmpty
                      ? 'Enter ${_d.profile[i].label.toLowerCase()}'
                      : null,
                ),
                const SizedBox(height: SvSpace.s12),
              ],
              _ParentGroup(father: _d.father, mother: _d.mother),
              const SizedBox(height: SvSpace.s12),
              BpTextField(
                label: 'Preferred Language',
                controller: _c.last,
                icon: LucideIcons.globe,
              ),
            ],
          ),
        ),
        BpButton('Save Changes', onPressed: _save),
      ],
    ),
  );
}

/// Figma `Profile / Edit Success` (`12558:76798`).
class EditSuccess extends StatelessWidget {
  const EditSuccess({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Personal Info',
    children: <Widget>[
      BpResultView(
        success: true,
        title: 'Profile Updated',
        message: 'Your personal information has been updated successfully.',
        primary: 'Back to Profile',
        onPrimary: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}
