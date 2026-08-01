//
//  PresentedScreenEnvironmentKey.swift
//  FLNavigation
//
//  Created by Francesco Leoni on 01/08/25.
//

import SwiftUI

private struct CurrentlyPresentedScreenEnvironmentKey: EnvironmentKey {

	static let defaultValue: PresentedScreen? = nil
}

public extension EnvironmentValues {

	/// The screen currently presented by this level of the hierarchy, or `nil` if none is.
	///
	/// Reports presentations only — `push` never affects it. The value is `Equatable`,
	/// so it can be observed with `onChange(of:)`.
	var presentedScreen: PresentedScreen? {
		get { self[CurrentlyPresentedScreenEnvironmentKey.self] }
		set { self[CurrentlyPresentedScreenEnvironmentKey.self] = newValue }
	}
}
