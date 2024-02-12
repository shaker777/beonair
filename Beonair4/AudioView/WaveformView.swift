//
//  WaveformView.swift
//  tourguide
//
//  Created by Alexander Troitsky on 30.12.2017.
//  Copyright © 2017 Speakermate. All rights reserved.
//

import UIKit

class WaveformView: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupView ()
    }
    
    lazy var lines:[CAShapeLayer]! = nil
    
    func setupView (){
        self.backgroundColor = UIColor.clear
        self.isOpaque = false

    }
    
    func setupLines() {
        if dataRaw ==  nil {return}
        self.layer.sublayers?.removeAll()
        lines = [CAShapeLayer] ()
        let shift = strokeWidth / 2
        for i in 0 ..< dataRaw.count {
            let line = drawLine(onLayer: self.layer,
                                fromPoint: CGPoint (x:CGFloat(i)*strokeWidth + shift, y:self.frame.size.height),
                                toPoint: CGPoint (x:CGFloat(i)*strokeWidth + shift, y:0))
            lines.append(line)
        }
    }
    
    var dataRaw: [Float]!
    var strokeWidth: CGFloat = 1.0
    
    var color:UIColor = TintColors.greenColor
    
    func updateDataRaw(_ data: [Float]?) {
        if data == nil || data?.count == 0 {
            if lines != nil && lines.count > 0{
                self.layer.sublayers?.removeAll()
                self.layer.sublayers = nil;
                lines = nil
                dataRaw = nil
            }
        } else {
            dataRaw = data
            strokeWidth = CGFloat(Float(self.frame.size.width) / Float(dataRaw.count))
            
            if lines == nil {
                setupLines ()
            }
            
            if lines.count > 0 {
                for i in 0 ..< dataRaw.count {
                    let line = lines[i] as CAShapeLayer
                    line.strokeStart = 0
                    line.strokeEnd = CGFloat(dataRaw[i])
                }
            }
        }
    }
    
    func drawLine(onLayer layer: CALayer, fromPoint start: CGPoint, toPoint end:CGPoint)  -> CAShapeLayer {
        let line = CAShapeLayer()
        let linePath = UIBezierPath()
        //print("start: \(start), end: \(end)")
        linePath.move(to: start)
        linePath.addLine(to: end)
        line.path = linePath.cgPath
        line.lineWidth = (self.frame.size.width/CGFloat(dataRaw.count))-2
        line.fillColor = self.color.cgColor
        line.opacity = 0.75
        line.strokeColor = self.color.cgColor
        layer.addSublayer(line)
        
        return line
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)

        if self.traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
            self.setupLines()
        }
    }
}
