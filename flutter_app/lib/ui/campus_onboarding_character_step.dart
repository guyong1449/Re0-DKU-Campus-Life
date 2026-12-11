part of 'campus_onboarding_flow.dart';

extension _OnboardingCharacterStep on _CampusOnboardingFlowState {
  Widget _characterStep() => LayoutBuilder(builder: (context, bounds) {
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
        return KeyedSubtree(
          key: const ValueKey('onboarding-character-step'),
          child: CampusProfileStudioEditor(
            key: _characterEditorKey,
            formKey: _characterFormKey,
            nameController: _nameController,
            customPronounController: _pronounController,
            appearance: _appearance,
            pronounChoice: _pronounChoice,
            onNameSubmitted: (_) => _next(),
            onAppearanceChanged: (updated) =>
                _updateOnboarding(() => _appearance = updated),
            onPronounChoiceChanged: (choice) => _updateOnboarding(() {
              _pronounChoice = choice;
              _pronounTouched = true;
            }),
            onLookSelected: _selectLook,
          ),
        );
      });
}
