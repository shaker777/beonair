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

-(void) awakeFromNib {
    [super awakeFromNib];
    [self initialize];
}

- (instancetype) initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]){
        [self initialize];
    }
    return self;
    
}


- (void) initialize
{
    self.backgroundColor = [UIColor clearColor];
    
    
    
    self.titleLabel.text = self.title;
    
}
- (void) layoutSubviews {
    NSLog(@"FOO: %f-%f", self.frame.size.width, self.frame.size.height);
    if (self.titleLabel == nil) {
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(15, 0, self.frame.size.width-30, self.frame.size.height)];
        self.titleLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
        self.titleLabel.textColor = [UIColor darkTextColor];
        self.titleLabel.backgroundColor = [UIColor yellowColor];
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
        [self addSubview:self.titleLabel];
    }
}

-(void) setTitle:(NSString *)title {
    self.titleLabel.text = title;
}

@end
