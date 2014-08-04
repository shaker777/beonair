//
//  CellLanguage.h
//  Speakermate
//
//  Created by Alexander Troitsky on 24.07.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellLanguage : UITableViewCell {
    IBOutlet UILabel *titleLabel;
}
- (void)setTitle:(NSString *)newTitle;
@end
