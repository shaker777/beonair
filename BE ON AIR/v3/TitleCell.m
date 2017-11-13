//
//  TitleCell.m
//  BeONAIR
//
//  Created by Alexander Troitsky on 12.11.2017.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import "TitleCell.h"

@interface TitleCell ()
@property (nonatomic, strong) UILabel *titleLabel;
@end

@implementation TitleCell

- (instancetype) initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]){
        [self initialize];
    }
    return self;
    
}


- (void) initialize
{
    self.backgroundColor = [UIColor clearColor];
    
    if (self.titleLabel == nil) {
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.frame.size.width, self.frame.size.height)];
        self.titleLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
        self.titleLabel.textColor = [UIColor darkTextColor];
        self.titleLabel.backgroundColor = [UIColor clearColor];
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
        [self addSubview:self.titleLabel];
    }
    self.titleLabel.text = self.title;

}
- (void) layoutSubviews {
    self.titleLabel.frame = CGRectMake(0, 10, self.frame.size.width, self.frame.size.height-10);
}

-(void) setTitle:(NSString *)title {
    self.titleLabel.text = title;
}

@end
