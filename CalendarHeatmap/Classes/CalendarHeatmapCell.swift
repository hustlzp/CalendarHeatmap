//
//  CalendarHeatmapCell.swift
//  fill-it-up
//
//  Created by Dongjie Zhang on 1/31/20.
//  Copyright © 2020 Zachary. All rights reserved.
//

import UIKit

open class CalendarHeatmapCell: UICollectionViewCell {
    
    open var config: CalendarHeatmapConfig! {
        didSet {
            backgroundColor = config.backgroundColor
        }
    }
    
    open var itemColor: UIColor = .clear {
        didSet {
            setNeedsDisplay()
        }
    }

    open var borderColor: UIColor = .clear {
        didSet {
            setNeedsDisplay()
        }
    }
    
    open override var isSelected: Bool {
        didSet {
            setNeedsDisplay()
        }
    }
    
    open override func draw(_ rect: CGRect) {
        let cornerRadius = config.itemCornerRadius
        let maxCornerRadius = min(bounds.width, bounds.height) * 0.5
        let finalCornerRadius = min(cornerRadius, maxCornerRadius)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: finalCornerRadius)
        itemColor.setFill()
        path.fill()

        if isSelected, config.allowItemSelection {
            config.selectedItemBorderColor.setStroke()
        } else {
            borderColor.setStroke()
        }
        // https://stackoverflow.com/a/50017818/1954737
        var transform = CGAffineTransform(
            translationX: config.itemBorderLineWidth / 2.0,
            y: config.itemBorderLineWidth / 2.0)
        transform = transform.scaledBy(
            x: (config.itemSide - config.itemBorderLineWidth) / config.itemSide,
            y: (config.itemSide - config.itemBorderLineWidth) / config.itemSide)
        if let cgPath = path.cgPath.copy(using: &transform) {
            let reducedPath = UIBezierPath(cgPath: cgPath)
            reducedPath.lineWidth = config.itemBorderLineWidth
            reducedPath.stroke()
        }
    }
}
