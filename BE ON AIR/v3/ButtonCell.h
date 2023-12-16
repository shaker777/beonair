//
//  ButtonCell.h
//  BeONAIR
//
//  Created by Alexander Troitsky on 12.11.2017.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ButtonCell : UITableViewCell
@property (nonatomic, strong) NSString *title;
@property (nonatomic, strong) NSString *subTitle;
@property (nonatomic) BOOL lightColor;
@property (nonatomic, strong) UIButton *button;
@end
