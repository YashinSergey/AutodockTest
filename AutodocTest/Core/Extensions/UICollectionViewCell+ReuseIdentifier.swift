//
//  UICollectionViewCell+ReuseIdentifier.swift
//  AutodocTest
//
//  Created by mr.Blue on 17.03.2026.
//

import UIKit

extension UICollectionViewCell {
    static var reuseIdentifier: String {
        String(describing: self)
    }
}
