//
//  String+Localized.swift
//  Tools
//
//  Created by k2moons on 2017/08/19.
//  Copyright (c) 2017 k2moons. All rights reserved.
//

import Foundation

private class BundleRecognizerClass {
    init() {
        bundle = Bundle(for: type(of: self))
    }

    let bundle: Bundle
}

public extension String {
    // Main Bundle
    var localized: String {
        let warning = "⚠️ [Not found localized string] for \(self) in Main Bundle"
        let bundle = Bundle.main
        let keyString = self
        // swiftlint:disable:next nslocalizedstring_key
        return NSLocalizedString(keyString, tableName: nil, bundle: bundle, value: warning, comment: "")
    }

    // Used bundle that caller exists
    func localized(_ object: AnyObject) -> String {
        let warning = "⚠️ [Not found localized string] for \(self) in \(String(describing: type(of: object))) Bundle"
        let bundle = Bundle(for: type(of: object))
        let keyString = self
        // swiftlint:disable:next nslocalizedstring_key
        return NSLocalizedString(keyString, tableName: nil, bundle: bundle, value: warning, comment: "")
    }

    var localizedWithTool: String {
        let warning = "⚠️ [Not found localized string] for \(self) in Main Bundle"
        let bundle = BundleRecognizerClass().bundle
        let keyString = self
        // swiftlint:disable:next nslocalizedstring_key
        return NSLocalizedString(keyString, tableName: nil, bundle: bundle, value: warning, comment: "")
    }
}
