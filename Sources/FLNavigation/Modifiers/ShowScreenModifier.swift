//
//  ShowScreenModifier.swift
//  BrainDump
//
//  Created by Francesco Leoni on 28/04/25.
//

import SwiftUI

struct ShowScreenModifier<Screen: View>: ViewModifier {

	@Environment(\.dismiss) var dismiss

	/// Owns the path and presentation slots, and the one `navigate` closure handed down.
	@StateObject private var router = NavigationRouter()

	var screenContent: (ModalScreen) -> Screen

	public func body(content: Content) -> some View {
		router.dismiss = dismiss

		return NavigationStack(path: $router.path) {
			content
				.navigationDestination(for: NavigationPathElement.self) { element in
					screenContent(element.screen)
						.environment(\.screen, element.screen)
				}
		}
		.environment(\.presentedScreen, router.presentedScreen)
		// The same closure on every pass, so a push or present doesn't invalidate every view
		// that reads `\.navigation`.
		.environment(\.navigation, router.navigate)
		.sheet(item: $router.modalScreenToShow) { element in
			screenContent(element.screen)
				.showScreen(screenContent)
				.environment(\.screen, element.screen)
		}
		.conditionalSheetOrFullScreenCover(item: $router.fullScreenToShow) { element in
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
