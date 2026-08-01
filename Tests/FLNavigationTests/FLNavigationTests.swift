import SwiftUI
import Testing
@testable import FLNavigation

private enum TestScreen: ModalScreen {

	case first
	case second

	var style: ModalStyle {
		switch self {
		case .first:
			return .modal

		case .second:
			return .fullScreen
		}
	}
}

@Test func screenDefaultsToNil() {
	#expect(EnvironmentValues().screen == nil)
}

@Test func screenRoundTripsTheSetValue() {
	var environment = EnvironmentValues()
	environment.screen = TestScreen.second

	#expect(environment.screen as? TestScreen == .second)
}

@Test func presentedScreenDefaultsToNil() {
	#expect(EnvironmentValues().presentedScreen == nil)
}

@Test func presentedScreenRoundTripsTheSetValue() {
	let presented = PresentedScreen(id: UUID(), screen: TestScreen.first, style: .modal)

	var environment = EnvironmentValues()
	environment.presentedScreen = presented

	#expect(environment.presentedScreen == presented)
	#expect(environment.presentedScreen?.screen as? TestScreen == .first)
}

/// `onChange(of:)` needs equality, so identity must be stable across rebuilds
/// of the same presentation and distinct between separate presentations.
@Test func presentedScreenComparesByIdentityNotByScreen() {
	let id = UUID()
	let a = PresentedScreen(id: id, screen: TestScreen.first, style: .modal)
	let b = PresentedScreen(id: id, screen: TestScreen.first, style: .modal)
	let c = PresentedScreen(id: UUID(), screen: TestScreen.first, style: .modal)

	#expect(a == b)
	#expect(a != c)
}
