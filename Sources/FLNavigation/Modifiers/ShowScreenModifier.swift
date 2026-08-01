//
//  ShowScreenModifier.swift
//  BrainDump
//
//  Created by Francesco Leoni on 28/04/25.
//

import SwiftUI

struct ShowScreenModifier<Screen: View>: ViewModifier {

	struct PathElement: Identifiable, Hashable {

		var id: UUID = UUID()
		var screen: ModalScreen

		func hash(into hasher: inout Hasher) {
			hasher.combine(id)
		}

		static func == (lhs: ShowScreenModifier<Screen>.PathElement, rhs: ShowScreenModifier<Screen>.PathElement) -> Bool {
			lhs.id == rhs.id
		}
	}

	@Environment(\.dismiss) var dismiss

	@State private var fullScreenToShow: PathElement?
	@State private var modalScreenToShow: PathElement?

	var screenContent: (ModalScreen) -> Screen

	@State private var path: [PathElement] = []

	/// The screen this level is currently presenting. Derived from the presentation
	/// slots only, so pushing never affects it.
	private var presentedScreen: PresentedScreen? {
		if let fullScreenToShow {
			return PresentedScreen(id: fullScreenToShow.id, screen: fullScreenToShow.screen, style: .fullScreen)
		}

		if let modalScreenToShow {
			return PresentedScreen(id: modalScreenToShow.id, screen: modalScreenToShow.screen, style: .modal)
		}

		return nil
	}

	public func body(content: Content) -> some View {
		NavigationStack(path: $path) {
			content
				.navigationDestination(for: PathElement.self) { element in
					screenContent(element.screen)
						.environment(\.screen, element.screen)
				}
		}
		.environment(\.presentedScreen, presentedScreen)
		.environment(\.navigation) { action in
#if os(iOS)
			UIImpactFeedbackGenerator().impactOccurred(intensity: 0.8)
#endif

			switch action {
			case .present(let screen):
				switch screen.style {
				case .modal:
					print("[Navigation] Present modal:", screen.displayName)
					fullScreenToShow = nil
					modalScreenToShow = PathElement(screen: screen)

				case .fullScreen:
					print("[Navigation] Present full screen:", screen.displayName)
					modalScreenToShow = nil
					fullScreenToShow = PathElement(screen: screen)
				}

			case .push(let screen):
				print("[Navigation] Push:", screen.displayName)
				path.append(PathElement(screen: screen))

			case .pop:
				print("[Navigation] Pop")
				path.removeLast()

			case .popToRoot:
				print("[Navigation] Pop to root")
				path = []

			case .setScreens(let screens):
				print("[Navigation] Set screens:", screens.map(\.displayName))
				path = screens.map { PathElement(screen: $0) }

			case .dismiss:
				print("[Navigation] Dismiss")
				dismiss()
			}
		}
		.sheet(item: $modalScreenToShow) { element in
			screenContent(element.screen)
				.showScreen(screenContent)
				.environment(\.screen, element.screen)
		}
		.conditionalSheetOrFullScreenCover(item: $fullScreenToShow) { element in
			screenContent(element.screen)
				.showScreen(screenContent)
				.environment(\.screen, element.screen)
		}
	}
}

public extension View {

	func showScreen<S: View>(@ViewBuilder _ screenContent: @escaping (ModalScreen) -> S) -> some View {
		modifier(ShowScreenModifier(screenContent: screenContent))
	}
}
