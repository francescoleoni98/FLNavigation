//
//  PresentedScreen.swift
//  FLNavigation
//
//  Created by Francesco Leoni on 01/08/25.
//

import Foundation

/// A screen currently presented modally, as reported by `\.presentedScreen`.
///
/// `ModalScreen` is a protocol, so `any ModalScreen` can never be `Equatable`.
/// This wrapper carries a stable identity alongside the screen so the value can be
/// compared — and therefore observed with `onChange(of:)`.
public struct PresentedScreen: Identifiable, Equatable {

	/// Identity of the presentation, stable for as long as the screen stays presented.
	public let id: UUID

	/// The screen being presented.
	public let screen: ModalScreen

	/// Whether it is presented as a sheet or as a full screen cover.
	public let style: ModalStyle

	public static func == (lhs: PresentedScreen, rhs: PresentedScreen) -> Bool {
		lhs.id == rhs.id
	}
}
