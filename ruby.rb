                                       WIDTH,HEIGHT=80,40;FACETS = 8;TABLE_R = 0.35;GIRDLE_R = 1.0
                                    CROWN_Y=0.55;PAVILION_Y=-1.3;CAM_DIST=5.0;LIGHT= [0.4, 0.6, -0.7]
                                 def normalize(v); len=Math.sqrt(v.sum {|c| c*c }); v.map { |c| c / len}
                              end; def cross(a, b); [a[1] * b[2] - a[2] * b[1],  a[2] * b[0] - a[0] * b[2], 
                           a[0]*b[1]-a[1] * b[0]]; end; def sub(a, b) = [a[0] - b[0], a[1] - b[1], a[2] -b[2]] 
                        def dot(a, b)=a[0]*b[0] + a[1] * b[1] + a[2] * b[2];def ring(n, y, r); (0...n).map do |i|
                     a=2*Math::PI*i/n;[r*Math.cos(a),y,r*Math.sin(a)];end;end;table_ring=ring(FACETS,CROWN_Y,TABLE_R) 
                  girdle_ring=ring(FACETS,0.0,GIRDLE_R);culet=[0.0, PAVILION_Y, 0.0] ; table_center = [0.0, CROWN_Y,0.0] 
               FACES=[];FACETS.times do |i|;j=(i+1)%FACETS; FACES << [[table_center, table_ring[i], table_ring[j]], :table] 
            FACES << [[table_ring[i], girdle_ring[i], girdle_ring[j]], :crown] ###############################################
         FACES<<[[table_ring[i],girdle_ring[j],table_ring[j]],:crown];FACES<<[[girdle_ring[i], culet, girdle_ring[j]], :pavilion] 
      end ; def rotate_y(p, a) ; x, y, z = p ; c, s = Math.cos(a), Math.sin(a) ; [x * c + z * s, y, -x * s + z * c] ; end ##########
   def rotate_x(p, a); x, y, z = p ; c, s = Math.cos(a), Math.sin(a) ; [x, y * c - z * s, y * s + z * c] ; end; PALETTES = { ##########
     table:    ".:+*#%@".chars,  crown:    ".,-~:;=!*#$@".chars,  pavilion: ".'\"^:;+x%@".chars,  }.freeze; #############################'
       def shade_to_char(kind,brightness);b = brightness.clamp(0.0, 1.0); palette = PALETTES[kind];palette[(b * (palette.size-1)).round]
         end; def shade_to_red_ansi(brightness); b = brightness.clamp(0.0, 1.0);  r = (100 + b * 155).to_i.clamp(0, 255) #############
           r=(100+ b * 155).to_i.clamp(0, 255);g=(b*90).to_i.clamp(0,255);bl=(20+b*110).to_i.clamp(0,255);"\e[38;2;#{r};#{g};#{bl}m"
             end;def render_frame(angle,tilt); zbuf = Array.new(WIDTH * HEIGHT, Float::INFINITY);chars=Array.new(WIDTH*HEIGHT,' ')
               colors=Array.new(WIDTH*HEIGHT,nil);FACES.each do|face,kind|;pts = face.map {|p| rotate_y(rotate_x(p,tilt),angle)}
                 normal=normalize(cross(sub(pts[2], pts[0]), sub(pts[1], pts[0]))); brightness = (dot(normal,LIGHT) + 1) / 2.0
                   ch=shade_to_char(kind,brightness); color = shade_to_red_ansi(brightness); screen = pts.map do |p|;x,y,z=p
                     scale=3.5*WIDTH/(z+CAM_DIST) / 2.2; sx = x * scale + WIDTH / 2.0; sy= -y*scale*0.5+HEIGHT/2.0;[sx,sy]
                       end; x0, y0 = screen[0]; x1,y1=screen[1]; x2,y2=screen[2]; d=(x1-x0) * (y2-y0) -(x2-x0)*(y1 - y0)
                         next if d.abs < 1e-9; xs = screen.map(&:first); ys=screen.map(&:last) #######################
                           min_x=[xs.min.floor,0].max;max_x=[xs.max.ceil, WIDTH-1].min; min_y = [ys.min.floor,0].max
                             max_y=[ys.max.ceil,HEIGHT-1].min;(min_y..max_y).each do|py|;(min_x..max_x).each do|px|
                               a=((x1-px)*(y2-py)-(x2-px)*(y1-py))/d;b=((x2-px) * (y0-py) - (x0-px) * (y2-py))/d
                                 c = 1-a- b; next unless a >= -0.001 && b >= -0.001 && c >= -0.001 ###########
                                   depth = a * pts[0][2] + b * pts[1][2] + c * pts[2][2] ###################
                                     idx=py * WIDTH + px; if depth<zbuf[idx] #############################
                                       zbuf[idx] = depth; chars[idx] = ch; colors[idx] = color #########
                                         end; end; end; end; out = +"\e[H"; HEIGHT.times do |y| ######
                                           (y * WIDTH...y * WIDTH + WIDTH).each do |idx| ###########
                                             out<<(colors[idx]||"")<<chars[idx];end;out<< "\e[0m\n"
                                               end; out; end;  if __FILE__ == $PROGRAM_NAME ####
                                                 frame_limit = ENV["GEM_FRAMES"]&.to_i #######
                                                   print "\e[2J\e[?25l"; angle= Math::PI / 8
                                                     frame = 0; begin; loop do ###########
                                                       print  render_frame(angle,   0.9)
                                                         angle  +=  0.06; frame += 1 #
                                                           break if  frame_limit  &&
                                                             frame >=  frame_limit
                                                               sleep 0.04;  end;
                                                                 ensure; print
                                                                  "\e[?25h\n" 
                                                                    ;;end;;
                                                                      end 
                                                                       #
