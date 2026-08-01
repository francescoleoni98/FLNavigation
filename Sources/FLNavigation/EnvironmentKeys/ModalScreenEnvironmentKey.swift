//
//  ModalScreenEnvironmentKey.swift
//  FLShared
//
//  Created by Francesco Leoni on 18/05/25.
//

import SwiftUI

private struct CurrentScreenEnvironmentKey: EnvironmentKey {

	static let defaultValue: ModalScreen? = nil
}

public extension EnvironmentValues {

	/// The screen the current view was built from, or `nil` at the root.
	var screen: ModalScreen? {
		get { self[CurrentScreenEnvironmentKey.self] }
		set { self[CurrentScreenEnvironmentKey.self] = newValue }
	}
}
