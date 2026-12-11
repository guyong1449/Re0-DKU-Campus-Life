part of 'campus_onboarding_flow.dart';

extension _OnboardingCharacterStep on _CampusOnboardingFlowState {
  Widget _characterStep() => LayoutBuilder(builder: (context, bounds) {
        final compact = bounds.maxWidth < 520;
        final previewHeight =
            compact ? (bounds.maxHeight * .26).clamp(108.0, 170.0) : 240.0;
        final preview = CampusHalfPortrait(
          key: ValueKey(
            'onboarding-preview:${_appearance.customPortrait?.avatarPath ?? _appearance.look.name}',
          ),
          appearance: _appearance,
          size: previewHeight,
          headshot: true,
          interactive: false,
        );
        final name = TextField(
          key: const ValueKey('onboarding-student-name'),
          controller: _nameController,
          textInputAction: TextInputAction.done,
          maxLength: 24,
          decoration: InputDecoration(
            isDense: compact,
            counterText: '',
            labelText: context.choose('Name', '姓名'),
            hintText: context.choose('Alex (default)', 'Alex（默认）'),
          ),
        );
        final pronounsSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.choose('What should we call you?', '希望被称呼为？'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                CampusChoiceChip(
                  key: const ValueKey('onboarding-pronoun-he'),
                  label: 'he/him',
                  selected: _pronounChoice == 'he',
                  onSelected: (_) => _updateOnboarding(() {
                    _pronounChoice = 'he';
                    _pronounTouched = true;
                  }),
                ),
                CampusChoiceChip(
                  key: const ValueKey('onboarding-pronoun-she'),
                  label: 'she/her',
                  selected: _pronounChoice == 'she',
                  onSelected: (_) => _updateOnboarding(() {
                    _pronounChoice = 'she';
                    _pronounTouched = true;
                  }),
                ),
                CampusChoiceChip(
                  key: const ValueKey('onboarding-pronoun-custom'),
                  label: context.choose('Other', '其他'),
                  selected: _pronounChoice == 'custom',
                  onSelected: (_) => _updateOnboarding(() {
                    _pronounChoice = 'custom';
                    _pronounTouched = true;
                  }),
                ),
              ],
            ),
            if (_pronounChoice == 'custom') ...[
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('onboarding-pronoun-custom-input'),
                controller: _pronounController,
                textInputAction: TextInputAction.done,
                maxLength: 20,
                decoration: InputDecoration(
                  isDense: true,
                  counterText: '',
                  labelText: context.choose('Custom pronoun / label', '自定义称呼'),
                  hintText: context.choose(
                    'Type how you want to be called',
                    '输入你想用的称呼',
                  ),
                ),
              ),
            ],
          ],
        );
        final characterControls = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            name,
            SizedBox(height: compact ? 8 : 12),
            pronounsSection,
            SizedBox(height: compact ? 8 : 12),
            CampusCustomPortraitActionBar(
              appearance: _appearance,
              compact: compact,
              onChanged: (updated) {
                _updateOnboarding(() => _appearance = updated);
              },
            ),
            if (!_appearance.hasCustomPortrait) ...[
              SizedBox(height: compact ? 8 : 12),
              CampusIdleFacePicker(
                appearance: _appearance,
                keyPrefix: 'onboarding-idle-face',
                onSelected: (frame) {
                  _updateOnboarding(
                      () => _appearance = _appearance.withIdleFace(frame));
                },
              ),
            ],
          ],
        );
        if (_showingCharacterGreeting) {
          final greetingHeight = (bounds.maxHeight - 64).clamp(0.0, 520.0);
          final greetingWidth = bounds.maxWidth.clamp(0.0, 360.0);
          final studentName =
              CampusRun.validStudentName(_nameController.text) ?? 'Alex';
          return Center(
            key: const ValueKey('onboarding-character-greeting'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.0, end: 0.0),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  builder: (context, progress, child) => Transform.translate(
                    offset: Offset(0, 12 * progress),
                    child: child,
                  ),
                  child: CampusHalfPortrait(
                    appearance: _appearance,
                    baseFrame: _appearance.look.welcomeSmileFrame,
                    size: greetingWidth,
                    resultHeight: greetingHeight,
                    fullBody: true,
                    interactive: false,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  studentName,
                  style: campusHeading.copyWith(fontSize: 22, color: gameInk),
                ),
              ],
            ),
          );
        }
        final header = Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: compact && bounds.maxHeight >= 340
              ? Column(children: [
                  preview,
                  const SizedBox(height: 12),
                  characterControls,
                ])
              : Row(children: [
                  preview,
                  const SizedBox(width: 12),
                  Expanded(child: characterControls),
                ]),
        );
        return Column(
          key: const ValueKey('onboarding-character-step'),
          children: [
            if (bounds.maxHeight < 620)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: (bounds.maxHeight - 120).clamp(0.0, double.infinity),
                ),
                child: SingleChildScrollView(child: header),
              )
            else
              header,
            Expanded(
              child: GridView.builder(
                key: const ValueKey('onboarding-character-grid'),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 108,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: CampusPortraitLook.values.length,
                itemBuilder: (context, index) {
                  final look = CampusPortraitLook.values[index];
                  final selected =
                      !_appearance.hasCustomPortrait && look == _appearance.look;
                  return Material(
                    color: panelLift,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: selected ? seafoam : cardLine,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('onboarding-look:${look.name}'),
                      onTap: () => _selectLook(look),
                      child: LayoutBuilder(
                        builder: (context, bounds) => CampusPortrait(
                          appearance: selected
                              ? _appearance
                              : CampusAppearance(portraitLook: look),
                          frame: selected
                              ? _appearance.preferredIdleFace
                              : look.welcomeSmileFrame,
                          size: bounds.maxHeight,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      });
}
