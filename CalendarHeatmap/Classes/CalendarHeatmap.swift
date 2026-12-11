//
//  HeatmapCalendar.swift
//  fill-it-up
//
//  Created by Dongjie Zhang on 1/22/20.
//  Copyright © 2020 Zachary. All rights reserved.
//

import UIKit

public protocol CalendarHeatmapDelegate: AnyObject {
    func colorFor(dateComponents: DateComponents) -> UIColor
    func borderColorFor(dateComponents: DateComponents) -> UIColor
    func didSelectedAt(dateComponents: DateComponents)
    func finishLoadCalendar()
}

public extension CalendarHeatmapDelegate {
    func borderColorFor(dateComponents: DateComponents) -> UIColor {
        return .clear
    }
    func didSelectedAt(dateComponents: DateComponents) {}
    func finishLoadCalendar() {}
}

open class CalendarHeatmap: UIView {
    
    // MARK: ui components
    private lazy var collectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: flowLayout)
        cv.delegate = self
        cv.dataSource = self
        cv.register(CalendarHeatmapCell.self, forCellWithReuseIdentifier: cellId)
        cv.contentInset = UIEdgeInsets(top: 0, left: config.contentLeftInset, bottom: 0, right: config.contentRightInset)
        cv.showsHorizontalScrollIndicator = false
        cv.showsVerticalScrollIndicator = false
        cv.layer.masksToBounds = false
        cv.backgroundColor = .clear
        return cv
    }()
    
    private lazy var flowLayout: UICollectionViewFlowLayout = {
        let flow = UICollectionViewFlowLayout()
        flow.scrollDirection = .horizontal
        flow.itemSize = CGSize(width: config.itemSide, height: config.itemSide)
        flow.sectionInset = UIEdgeInsets(top: config.monthHeight, left: 0, bottom: 0, right: 0)
        flow.minimumLineSpacing = config.lineSpacing
        flow.minimumInteritemSpacing = config.interitemSpacing
        return flow
    }()
    
    private lazy var weekDayView: WeekDayView = {
        return WeekDayView(config: config)
    }()
    
    private lazy var monthHeaderView: MonthHeaderView = {
        return MonthHeaderView(config: config)
    }()
    
    private let cellId = "CalendarHeatmapCellId"
    private let config: CalendarHeatmapConfig
    private var startDate: Date
    private var endDate: Date
    
    private var calendarData: CalendarHeatmapData?
    
    open weak var delegate: CalendarHeatmapDelegate?
    
    public init(config: CalendarHeatmapConfig = CalendarHeatmapConfig(), startDate: Date, endDate: Date = Date()) {
        self.config = config
        self.startDate = startDate
        self.endDate = endDate
        super.init(frame: .zero)
        render()
        setup()
    }
    
    public func reload() {
        collectionView.reloadData()
    }
    
    public func reload(newStartDate: Date?, newEndDate: Date?) {
        guard newStartDate != nil || newEndDate != nil else {
            reload()
            return
        }
        startDate = newStartDate ?? startDate
        endDate = newEndDate ?? endDate
        setup()
    }
    
    public func scrollTo(date: Date, at: UICollectionView.ScrollPosition, animated: Bool) {
        let difference = Date.daysBetween(start: startDate, end: date)
        collectionView.scrollToItem(at: IndexPath(item: difference - 1, section: 0), at: at, animated: animated)
    }
    
    private func setup() {
        backgroundColor = config.backgroundColor
        DispatchQueue.global(qos: .userInteractive).async {
            // calculate calendar date in background
            self.calendarData = CalendarHeatmapData(config: self.config,
                                                    startDate: self.startDate,
                                                    endDate: self.endDate)
            self.monthHeaderView.build(headers: self.calendarData!.headerData)
            DispatchQueue.main.async { [weak self] in
                // then reload
                self?.collectionView.reloadData()
                self?.delegate?.finishLoadCalendar()
            }
        }
    }
    
    private func render() {
        clipsToBounds = true
        
        addSubview(collectionView)
        if config.showWeekDay {
            addSubview(weekDayView)
        }
        collectionView.addSubview(monthHeaderView)
        collectionView.bringSubviewToFront(monthHeaderView)
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        if config.showWeekDay {
            weekDayView.translatesAutoresizingMaskIntoConstraints = false
        }
        monthHeaderView.translatesAutoresizingMaskIntoConstraints = false

        if config.showWeekDay {
            NSLayoutConstraint.activate([
                weekDayView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
                weekDayView.topAnchor.constraint(equalTo: self.topAnchor),
                weekDayView.widthAnchor.constraint(equalToConstant: config.weekDayWidth)
            ])
        }
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: self.topAnchor),
            collectionView.heightAnchor.constraint(equalToConstant: config.itemSide * 7 + config.interitemSpacing * 6 + config.monthHeight),
            collectionView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            monthHeaderView.topAnchor.constraint(equalTo: collectionView.topAnchor),
            monthHeaderView.leadingAnchor.constraint(equalTo: collectionView.leadingAnchor),
            monthHeaderView.heightAnchor.constraint(equalToConstant: config.monthHeight)
        ])
        if config.showWeekDay {
            NSLayoutConstraint.activate([
                collectionView.leadingAnchor.constraint(equalTo: weekDayView.trailingAnchor),
            ])
        } else {
            NSLayoutConstraint.activate([
                collectionView.leadingAnchor.constraint(equalTo: self.leadingAnchor)
            ])
        }
        let bottomConstraint = collectionView.bottomAnchor.constraint(equalTo: self.bottomAnchor)
        bottomConstraint.priority = .defaultLow
        bottomConstraint.isActive = true
    }
    
    public required init?(coder: NSCoder) {
        fatalError("no storyboard implementation, should not enter here")
    }
}

extension CalendarHeatmap: UICollectionViewDelegate, UICollectionViewDataSource {
    
    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return calendarData?.daysCount ?? 0
    }
    
    open func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellId, for: indexPath) as! CalendarHeatmapCell
        cell.config = config
        if let date = calendarData?.itemAt(indexPath: indexPath) {
            let dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: date)

            let itemColor = delegate?.colorFor(dateComponents: dateComponents)
            cell.itemColor = itemColor ?? .clear

            let borderColor = delegate?.borderColorFor(dateComponents: dateComponents)
            cell.borderColor = borderColor ?? .clear
        }

        return cell
    }
    
    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let date = calendarData?.itemAt(indexPath: indexPath) else { return }
        delegate?.didSelectedAt(dateComponents: Calendar.current.dateComponents([.year, .month, .day], from: date))
    }
}
