//
//  NavigationRouter.swift
//  FLNavigation
//

import os
import SwiftUI

/// One screen in a navigation path or presentation slot, with its own identity.
struct NavigationPathElement: Identifiable, Hashable {

	var id: UUID = UUID()
	var screen: ModalScreen

	func hash(into hasher: inout Hasher) {
		hasher.combine(id)
	}

	static func == (lhs: NavigationPathElement, rhs: NavigationPathElement) -> Bool {
		lhs.id == rhs.id
	}
}

/// The navigation state of one `showScreen` level, and the action that changes it.
///
/// `navigate` is created once and lives as long as the router. SwiftUI can't compare closures,
/// so handing views a new one on every body pass (as the modifier used to) invalidated every
/// view reading `\.navigation` each time a screen was pushed or presented: on a busy root, that
/// rebuilt the whole screen before the transition could start.
@MainActor
final class NavigationRouter: ObservableObject {

	@Published var path: [NavigationPathElement] = []
	@Published var modalScreenToShow: NavigationPathElement?
	@Published var fullScreenToShow: NavigationPathElement?

	/// The `dismiss` of the view this router belongs to. Refreshed by the modifier on each pass.
	var dismiss: DismissAction?

	private(set) lazy var navigate: NavigationScreenAction = { [weak self] action in
		self?.perform(action)
	}

#if os(iOS)
	/// Reused: a new generator per tap has to wake the Taptic Engine each time.
	private lazy var haptics = UIImpactFeedbackGenerator()
#endif

	private static let logger = Logger(subsystem: "FLNavigation", category: "navigation")

	/// The screen this level is currently presenting. Derived from the presentation slots only,
	/// so pushing never affects it.
	var presentedScreen: PresentedScreen? {
		if let fullScreenToShow {
			return PresentedScreen(id: fullScreenToShow.id, screen: fullScreenToShow.screen, style: .fullScreen)
		}

		if let modalScreenToShow {
			return PresentedScreen(id: modalScreenToShow.id, screen: modalScreenToShow.screen, style: .modal)
		}

		return nil
	}

	private func perform(_ action: NavigationAction) {
#if os(iOS)
		haptics.impactOccurred(intensity: 0.8)
#endif

		switch action {
		case .present(let screen):
			switch screen.style {
			case .modal:
				Self.logger.debug("Present modal: \(screen.displayName, privacy: .public)")
				fullScreenToShow = nil
				modalScreenToShow = NavigationPathElement(screen: screen)

			case .fullScreen:
				Self.logger.debug("Present full screen: \(screen.displayName, privacy: .public)")
				modalScreenToShow = nil
				fullScreenToShow = NavigationPathElement(screen: screen)
			}

		case .push(let screen):
			Self.logger.debug("Push: \(screen.displayName, privacy: .public)")
			path.append(NavigationPathElement(screen: screen))

		case .pop:
			Self.logger.debug("Pop")
			guard !path.isEmpty else { return }
			path.removeLast()

		case .popToRoot:
			Self.logger.debug("Pop to root")
			path = []

		case .setScreens(let screens):
			Self.logger.debug("Set screens: \(screens.map(\.displayName), privacy: .public)")
			path = screens.map { NavigationPathElement(screen: $0) }

		case .dismiss:
			Self.logger.debug("Dismiss")
			dismiss?()
		}
	}
}
